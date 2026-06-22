module Ruboto
  module Util
    module Setup
      # HTTP download + unzip helpers, with cookie jar for the legacy
      # oracle.com java download path.
      module Downloader
        private

        def cookie_header
          return {} if @cookies.empty?
          {'Cookie' => @cookies.join(';')}
        end

        def store_cookie(response)
          return unless response['set-cookie']
          header = response['set-cookie']
          header.gsub! /expires=.{3},/, ''
          header.split(',').each do |cookie|
            cookie_value = cookie.strip.slice(/^.*?;/).chomp(';')
            if cookie_value =~ /^(.*?)=(.*)$/
              name = $1
              @cookies.delete_if { |c| c =~ /^#{name}=/ }
            end
            @cookies << cookie_value unless cookie_value =~ /^.*?=$/
          end
          @cookies.uniq!
        end

        def process_response(response)
          store_cookie(response)
          if response.code == '302'
            redirect_url = response['location']
            puts "Following redirect to #{redirect_url}"
            url = URI.parse(redirect_url)
            if redirect_url =~ /^http:\/\//
              Net::HTTP.start(url.host, url.port) do |http|
                response = http.get(redirect_url, cookie_header)
                response.body
              end
            else
              http = Net::HTTP.new(url.host, url.port)
              http.use_ssl = true
              http.verify_mode = OpenSSL::SSL::VERIFY_NONE
              response = http.get(redirect_url, cookie_header)
              response.body
            end
            return process_response(response)
          elsif response.code != '200'
            raise "Got response code #{response.code}"
          end
          response
        end

        def process_download(filename, uri)
          body = ''
          Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == 'https', verify_mode: OpenSSL::SSL::VERIFY_NONE).request_get(uri.path) do |response|
            unless response.is_a?(Net::HTTPSuccess)
              raise "Download failed: #{response.code} #{response.message}: #{response.body if response.response_body_permitted?}"
            end
            length = response['Content-Length'].to_i
            response.read_body do |fragment|
              body << fragment
              print "Downloading #{filename}: #{body.length / 1024**2}MB/#{length / 1024**2}MB #{(body.length * 100) / length}%\r"
            end
          end
          puts
          File.open(filename, 'wb') { |f| f << body }
        end

        def download(file_name)
          print "Downloading #{file_name}: \r"
          uri = URI("https://dl.google.com/android/repository/#{file_name}")
          process_download(file_name, uri)
        end

        def unzip(accept_all, asdk_file_name, extract_to='.')
          require 'zip'
          puts "Unzipping #{asdk_file_name.inspect}"
          Zip::File.open(asdk_file_name) do |zipfile|
            zipfile.each do |f|
              f.restore_permissions = true
              f.extract("#{extract_to}/#{f.name}") { accept_all }
            end
          end
        end
      end
    end
  end
end

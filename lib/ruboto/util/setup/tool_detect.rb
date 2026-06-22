module Ruboto
  module Util
    module Setup
      # Probes the filesystem + $PATH for android sdk components, sets
      # the @*_loc ivars used by Installer.
      module ToolDetect
        private

        def get_tools_version(type='tool', repo_url = REPOSITORY_URL, host_os = nil)
          require 'rexml/document'
          require 'open-uri'

          doc = REXML::Document.new(open(repo_url))
          doc.root.elements.to_a("sdk:#{type}").map do |t|
            r = t.elements['sdk:revision']
            major = r.elements['sdk:major']
            minor = r.elements['sdk:minor']
            micro = r.elements['sdk:micro']
            prev = r.elements['sdk:preview']
            next if prev
            url = t.elements['sdk:archives/sdk:archive/sdk:url'].text
            pkg_host_os = t.elements['sdk:archives/sdk:archive/sdk:host-os'].text
            next if host_os && pkg_host_os != host_os
            version = major.text
            version += ".#{minor.text}" if minor
            version += ".#{micro.text}" if micro
            version += "_rc#{prev.text}" if prev
            [version, url]
          end.compact.sort_by { |v| Gem::Version.new(v[0].gsub('_', '.')) }.last
        end

        def get_android_sdk_version
          require 'net/http'
          require 'uri'

          # Get's the Page to Scrape

          # TODO(uwe):  Should use this, but I get certificate verification errors
          # page_content = Net::HTTP.get(URI.parse(SDK_DOWNLOAD_PAGE))
          # ODOT

          # TODO(uwe): Using this instead.  Maybe use this as fallback with user confirmation?
          require 'openssl'
          uri = URI(SDK_DOWNLOAD_PAGE)
          req = Net::HTTP::Get.new(uri.path)
          res = Net::HTTP.start(uri.host, uri.port,
              use_ssl: uri.scheme == 'https',
              verify_mode: OpenSSL::SSL::VERIFY_NONE) do |https|
            https.request(req)
          end
          page_content = res.body
          # ODOT

          links = page_content.scan(/>sdk-tools-#{android_package_os_id}-(\d+).zip</)
          raise "SDK link cannot be found on download page: #{SDK_DOWNLOAD_PAGE}" if links.empty?
          links[0][0]
        end

        def check_all(api_levels)
          @existing_paths ||= []
          @missing_paths ||= []

          @java_loc = check_for('java', 'Java runtime', ENV['JAVA_HOME'] && "#{ENV['JAVA_HOME']}/bin/java")
          @javac_loc = check_for('javac', 'Java Compiler', ENV['JAVA_HOME'] && "#{ENV['JAVA_HOME']}/bin/javac")
          check_for_android_sdk
          check_for_emulator
          check_for_platform_tools
          check_for_build_tools
          api_levels.each { |api_level| check_for_android_platform(api_level) }

          @existing_paths.uniq!
          @missing_paths.uniq!

          puts
          ok = @java_loc && @javac_loc && @android_loc && @emulator_loc &&
              @adb_loc && @dx_loc && @platform_sdk_loc.all? { |_, path| !path.nil? }
          puts "    #{ok ? '*** Ruboto setup is OK! ***' : '!!! Ruboto setup is NOT OK !!!'}\n\n"
          ok
        end

        def check_for_emulator
          @emulator_loc = check_for('emulator', 'Android Emulator',
                                    File.join(android_package_directory, 'tools', 'emulator'))
        end

        def check_for_platform_tools
          @adb_loc = check_for('adb', 'Android SDK Command adb',
                               File.join(android_package_directory, 'platform-tools', windows? ? 'adb.exe' : 'adb'))
        end

        def check_for_build_tools
          dx_locations = Dir[File.join android_package_directory, 'build-tools', '*', windows? ? 'dx.bat' : 'dx']
          sorted_dx_locations = dx_locations.sort_by { |f| Gem::Version.new f[%r{build-tools/[^/]+/(\d{1,}[.]){2}\d{1,}(_rc\d)?}]}
          @dx_loc = check_for('dx', 'Android SDK Command dx', sorted_dx_locations[-1])
        end

        def check_for_android_sdk
          @android_loc = check_for('android', 'Android Package Installer',
                                   File.join(android_package_directory, 'tools', windows? ? 'android.bat' : 'android'))
          check_for('sdkmanager', 'Android SDK Manager',
                                   File.join(android_package_directory, 'tools', 'bin', windows? ? 'sdkmanager.bat' : 'sdkmanager'))
        end

        def check_for(cmd, pretty_name=nil, alt_dir=nil)
          rv = which(cmd)
          rv = nil if rv && rv.empty?

          if rv
            @existing_paths << File.dirname(rv)
          elsif alt_dir && File.exist?(alt_dir)
            rv = alt_dir
            if windows?
              ENV['PATH'] = "#{File.dirname(rv).gsub('/', '\\')};#{ENV['PATH']}"
            else
              ENV['PATH'] = "#{File.dirname(rv)}:#{ENV['PATH']}"
            end
            @missing_paths << "#{File.dirname(rv)}"
          end

          puts "#{'%-25s' % (pretty_name || cmd)}: #{(rv ? 'Found' : 'Not found')}"
          rv
        end

        def check_for_android_platform(api_level)
          @platform_sdk_loc[api_level] = File.expand_path "#{android_package_directory}/platforms/#{api_level}"
          found = File.exist? @platform_sdk_loc[api_level]
          @platform_sdk_loc[api_level] = nil unless found
          puts "#{'%-25s' % "Platform SDK #{api_level}"}: #{(found ? 'Found' : 'Not found')}"
        rescue
          @platform_sdk_loc[api_level] = nil
        end
      end
    end
  end
end

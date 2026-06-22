module Ruboto
  module Util
    module Setup
      # JDK + OS package installation. Linux uses apt/yum, mac is a noop
      # (assumes brew or system jdk), windows still wires up the legacy
      # oracle download dance.
      module JavaInstall
        private

        def install_package(accept_all, package_name, pretty_name)
          case android_package_os_id
          when LINUX
            puts "#{pretty_name} was not found."
            installer = package_installer
            if installer
              unless accept_all
                print 'Would you like to and install it? (Y/n): '
                a = STDIN.gets.chomp.upcase
              end
              if accept_all || a == 'Y' || a.empty?
                puts "sudo #{installer} install -y #{package_name}"
                IO.popen("sudo #{installer} install -y #{package_name}") do |io|
                  while (l = io.gets)
                    puts l
                  end
                end
              else
                puts
                puts "You can install #{pretty_name} manually by:"
                puts "sudo #{installer} install #{package_name}"
                puts
              end
            else
              puts "Package installer not found. You'll need to install #{pretty_name} manually."
            end
          else
            raise "Unknown host os for package install: #{RbConfig::CONFIG['host_os']}"
          end
        end

        def install_java(accept_all)
          case android_package_os_id
          when MAC_OS_X
          when LINUX
            install_package(accept_all, 'default-jdk', 'Default Java Development Kit')
          when WINDOWS
            puts 'Java JDK was not found.'
            unless accept_all
              print 'Would you like to download and install it? (Y/n): '
              a = STDIN.gets.chomp.upcase
            end
            if accept_all || a == 'Y' || a.empty?
              java_installer_file_name = 'jdk-7-windows-x64.exe'
              require 'net/http'
              require 'net/https'
              resp = nil
              @cookies = %w(gpw_e24=http%3A%2F%2Fwww.oracle.com)
              puts 'Downloading...'
              Net::HTTP.start('download.oracle.com') do |http|
                resp, _ = http.get("/otn-pub/java/jdk/7/#{java_installer_file_name}", cookie_header)
                resp.body
              end
              resp = process_response(resp)
              open(java_installer_file_name, 'wb') { |file| file.write(resp.body) }
              puts "Installing #{java_installer_file_name}..."
              system java_installer_file_name
              raise "Unexpected exit code while installing Java: #{$?.exitstatus}" unless $? == 0
              FileUtils.rm_f java_installer_file_name
            else
              puts
              puts 'You can download and install the Java JDK manually from'
              puts 'http://www.oracle.com/technetwork/java/javase/downloads/jdk7-downloads-1880260.html'
              puts
            end
            unless check_for('javac')
              ENV['JAVA_HOME'] = 'c:\\Program Files\\Java\\jdk1.7.0'
              if Dir.exist?(ENV['JAVA_HOME'])
                @javac_loc = "#{ENV['JAVA_HOME'].gsub('\\', '/')}/bin/javac"
                puts "Setting the JAVA_HOME environment variable to #{ENV['JAVA_HOME']}"
                system %Q{setx JAVA_HOME "#{ENV['JAVA_HOME']}"}
                @missing_paths << "#{File.dirname(@javac_loc)}"
              end
            end
          else
            raise "Unknown host os: #{android_package_os_id}"
          end
        end
      end
    end
  end
end

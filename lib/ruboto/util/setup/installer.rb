module Ruboto
  module Util
    module Setup
      # Drives the actual install steps + final PATH rewriting.
      # Depends on ToolDetect for the @*_loc state and on Downloader for
      # the network bits.
      module Installer
        private

        def install_all(accept_all, api_levels)
          install_java(accept_all) unless @java_loc && @javac_loc
          install_android_sdk(accept_all) unless @android_loc

          # build-tools, platform-tools, tools
          install_android_tools(accept_all) unless @dx_loc && @adb_loc && @emulator_loc

          if @android_loc
            api_levels.each do |api_level|
              install_platform(accept_all, api_level) unless @platform_sdk_loc[api_level]
            end
          end
          check_all(api_levels)
        end

        def install_android_sdk(accept_all)
          unless @android_loc
            puts 'Android package installer not found.'
            unless accept_all
              print 'Would you like to download and install it? (Y/n): '
              a = STDIN.gets.chomp.upcase
            end
            if accept_all || a == 'Y' || a.empty?
              Dir.chdir File.expand_path('~/') do
                FileUtils.mkdir_p android_package_directory
                Dir.chdir android_package_directory do
                  asdk_file_name = "sdk-tools-#{android_package_os_id}-#{get_android_sdk_version}.zip"
                  download(asdk_file_name)
                  unzip(accept_all, asdk_file_name)
                  FileUtils.rm_f asdk_file_name
                end
              end
            end
            check_for_android_sdk
            unless @android_loc.nil?
              ENV['ANDROID_HOME'] = (File.expand_path File.dirname(@android_loc)+'/..').gsub(File::SEPARATOR, File::ALT_SEPARATOR || File::SEPARATOR)
              puts "Setting the ANDROID_HOME environment variable to #{ENV['ANDROID_HOME']}"
              if windows?
                system %Q{setx ANDROID_HOME "#{ENV['ANDROID_HOME']}"}
              end
              @missing_paths << "#{File.dirname(@android_loc)}"
            end
          end
        end

        def install_android_tools(accept_all)
          if @android_loc and (@dx_loc.nil? || @adb_loc.nil? || @emulator_loc.nil?)
            puts 'Android tools not found.'
            unless accept_all
              print 'Would you like to download and install them? (Y/n): '
              a = STDIN.gets.chomp.upcase
            end
            if accept_all || a == 'Y' || a.empty?
              build_tools = latest_build_tools_package
              packages = ['platform-tools', 'emulator', build_tools].compact
              puts "Installing #{packages}"
              update_cmd = "#{sdkmanager_cmd} '#{packages.join("' '")}'"
              update_sdk(update_cmd, accept_all)
              check_for_build_tools
              check_for_platform_tools
              check_for_emulator
            end
          end
        end

        # ask sdkmanager what build-tools versions exist, pick the highest stable one
        def latest_build_tools_package
          versions = `#{sdkmanager_cmd} --list`.scan(/build-tools;(\d+\.\d+\.\d+)\b/).flatten.uniq
          return nil if versions.empty?
          latest = versions.sort_by { |v| Gem::Version.new(v) }.last
          "build-tools;#{latest}"
        end

        # prefer the modern cmdline-tools path, fall back to legacy tools/bin
        def sdkmanager_cmd
          exe = windows? ? 'sdkmanager.bat' : 'sdkmanager'
          home = ENV['ANDROID_HOME'] || ENV['ANDROID_SDK']
          if home
            modern = File.join(home, 'cmdline-tools', 'latest', 'bin', exe)
            return modern if File.exist?(modern)
            legacy = File.join(home, 'tools', 'bin', exe)
            return legacy if File.exist?(legacy)
          end
          exe
        end

        def install_platform(accept_all, api_level)
          puts "Android platform SDK for #{api_level} not found."
          unless accept_all
            print 'Would you like to download and install it? (Y/n): '
            a = STDIN.gets.chomp.upcase
          end
          if accept_all || a == 'Y' || a.empty?
            level = api_level[/\d+/]
            packages = `#{sdkmanager_cmd} --list`.scan(/\b(?:system-images|platforms);android-#{level}(?:;.*?;[a-zA-z0-9-]+)?/)
            puts "Installing #{packages}"
            update_cmd = "#{sdkmanager_cmd} '#{packages.join("' '")}'"
            update_sdk(update_cmd, accept_all)
            check_for_android_platform(api_level)
          end
        end

        def update_sdk(update_cmd, accept_all)
          if accept_all
            IO.popen(update_cmd, 'r+', external_encoding: Encoding::BINARY) do |cmd_io|
              begin
                output = ''.encode(Encoding::BINARY)
                question_pattern = /.*Accept\?\s*\(y\/N\): /m
                STDOUT.sync = true
                cmd_io.each_char do |text|
                  print text
                  output << text
                  if output =~ question_pattern
                    cmd_io.puts 'y'
                    output.sub! question_pattern, ''
                  end
                end
              rescue Errno::EIO
                # This probably just means that the process has finished giving output.
              end
            end
          else
            system update_cmd
          end
        end

      end
    end
  end
end

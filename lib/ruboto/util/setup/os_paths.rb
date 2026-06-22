module Ruboto
  module Util
    module Setup
      # OS detection + path helpers. Pure functions plus a few constants.
      module OsPaths
        # OS independent "which"
        # From: http://stackoverflow.com/questions/2108727/which-in-ruby-checking-if-program-exists-in-path-from-ruby
        def which(cmd)
          exts = ENV['PATHEXT'] ? ENV['PATHEXT'].split(';') : ['']
          ENV['PATH'].split(File::PATH_SEPARATOR).each do |path|
            exts.each do |ext|
              exe = File.join(path, "#{cmd}#{ext}")
              if File.executable?(exe) and not File.directory?(exe)
                exe.gsub!('\\', '/') if windows?
                return exe
              end
            end
          end
          nil
        end

        private

        def android_package_os_id
          case RbConfig::CONFIG['host_os']
          when /^darwin(.*)/
            MAC_OS_X
          when /linux/
            LINUX
          when /^mswin32|windows|mingw32/
            WINDOWS
          else
            raise "Unkown operating system: #{RbConfig::CONFIG['host_os'].inspect}"
          end
        end

        def mac_os_x?
          android_package_os_id == MAC_OS_X
        end

        def windows?
          android_package_os_id == WINDOWS
        end

        def android_package_directory
          return ENV['ANDROID_SDK'] if ENV['ANDROID_SDK']
          return ENV['ANDROID_HOME'] if ENV['ANDROID_HOME']
          adb_location = which('adb')
          return File.dirname(File.dirname(Pathname.new(adb_location).realpath)) if adb_location
          search_path = windows? ?
              ['AppData/Local/Android/android-sdk'] :
              %W(Library/Android/sdk android-sdk-#{android_package_os_id} android-sdk)
          sdk_dir = search_path.find{|path| File.exist? File.join(File.expand_path('~'), path)}
          File.join File.expand_path('~'), sdk_dir || search_path[0]
        end

        def package_installer
          case android_package_os_id
          when LINUX
            which('apt-get') or which('yum')
          else
            ## Error
            nil
          end
        end

        def path_setup_file
          case android_package_os_id
          when MAC_OS_X
            '.profile'
          when LINUX
            '.bashrc'
          when WINDOWS
            ## Error
            'windows'
          else
            ## Error
            nil
          end
        end
      end
    end
  end
end

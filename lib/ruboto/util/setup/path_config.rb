module Ruboto
  module Util
    module Setup
      # Final step: rewrites the shell rc + ~/.rubotorc to put new SDK
      # bins on $PATH.
      module PathConfig
        private

        def config_path(accept_all)
          unless @missing_paths.empty?
            puts "\nYou are missing some paths.  Execute these lines to add them:\n\n"
            if windows?
              @missing_paths.each do |path|
                puts %Q{    set PATH="#{path.gsub '/', '\\'};%PATH%"}
              end
              old_path = ENV['PATH'].split(';')
              new_path = (@missing_paths.map { |path| path.gsub '/', '\\' } + old_path).uniq.join(';')
              if new_path.size <= 1024
                system %Q{setx PATH "#{new_path}"}
              else
                puts "\nYour path is HUGE:  #{new_path.size} characters.  It cannot be saved permanently:\n\n"
                puts new_path.gsub(';', "\n")
                puts
              end
            else
              @missing_paths.each do |path|
                puts %Q{    export PATH="#{path}:$PATH"}
              end
              puts
              unless accept_all
                print "\nWould you like to append these lines to your configuration script? (Y/n): "
                a = STDIN.gets.chomp.upcase
              end
              if accept_all || a == 'Y' || a.empty?
                unless accept_all
                  print "What script do you use to configure your PATH? (#{path_setup_file}): "
                  a = STDIN.gets.chomp.downcase
                end
                rubotorc = '~/.rubotorc'
                File.open(File.expand_path(rubotorc), 'w') do |f|
                  (@existing_paths + @missing_paths - %w(/usr/bin)).uniq.sort.each do |path|
                    f << %Q{PATH="#{path}:$PATH"\n}
                  end
                end
                config_file_name = File.expand_path("~/#{a.nil? || a.empty? ? path_setup_file : a}")
                unless File.exist? config_file_name
                  puts "Your path configuration script (#{config_file_name}) does not exist, Ruboto will create a new one."
                  system "touch #{config_file_name}"
                end

                old_config = File.read(config_file_name)
                new_config = old_config.dup
                new_config.gsub! /\n*# BEGIN Ruboto setup\n.*?\n# END Ruboto setup\n*/m, "\n\n"
                new_config << "\n\n# BEGIN Ruboto setup\n"
                new_config << "source #{rubotorc}\n"
                new_config << "# END Ruboto setup\n\n"
                File.open(config_file_name, 'wb') { |f| f << new_config }
                puts "Updated #{config_file_name} to load the #{rubotorc} config file."
                puts 'Please close your command window and reopen, or run'
                puts
                puts "    source #{rubotorc}"
                puts
              end
            end
          end
        end
      end
    end
  end
end

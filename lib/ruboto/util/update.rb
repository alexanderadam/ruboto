require 'ruboto/version'
require 'ruboto/core_ext/rexml'
require 'ruboto/sdk_locations'
require 'ruboto/util/build'

module Ruboto
  module Util
    module Update
      include Build
      include Ruboto::SdkVersions
      include Ruboto::SdkLocations

      DEXMAKER_JAR = 'dexmaker-2.2.0.jar'
      DX_JAR = 'dx.jar'
      TARGET_VERSION_REGEXP = /^(target=android-)(\d+)$/
    end
  end
end

require 'ruboto/util/update/sources'
require 'ruboto/util/update/android_project'
require 'ruboto/util/update/jruby_repack'

module Ruboto
  module Util
    module Update

      ###########################################################################
      #
      # Updating components
      #

      def update_jruby(force, version, explicit = false)
        gradle_project = File.exist?('build.gradle') || File.exist?('settings.gradle')
        installed_jruby_core = Dir.glob('libs/jruby-core-*.jar')[0]
        installed_jruby_stdlib = Dir.glob('libs/jruby-stdlib-*.jar')[0]

        # Gradle projects can start with an empty libs/; only the legacy Ant
        # layout needs both jars present before we'll touch anything.
        unless force || gradle_project || (installed_jruby_core && installed_jruby_stdlib)
          puts "Cannot find existing jruby jars in libs. Make sure you're in the root directory of your app." if explicit
          return false
        end

        install_jruby_jars_gem(version)
        begin
          gem('jruby-jars', version) if version
          require 'jruby-jars'
        rescue LoadError
          puts $!
          puts "Could not find the jruby-jars gem.  You need it to include JRuby in your app.  Please install it using\n\n    gem install jruby-jars\n\n"
          return false
        end
        new_jruby_version = JRubyJars::VERSION

        unless force
          current_jruby_version = installed_jruby_core ? installed_jruby_core[16..-5] : 'None'
          if current_jruby_version == new_jruby_version
            puts "JRuby is up to date at version #{new_jruby_version}. Make sure you 'gem update jruby-jars' if there is a new version."
            return false
          end

          puts "Current jruby version: #{current_jruby_version}"
          puts "New jruby version: #{new_jruby_version}"
        end

        FileUtils.mkdir_p 'libs'
        copier = AssetCopier.new Ruboto::ASSETS, File.expand_path('.')
        log_action("Removing #{installed_jruby_core}") { File.delete *Dir.glob('libs/jruby-core-*.jar') } if installed_jruby_core
        log_action("Removing #{installed_jruby_stdlib}") { File.delete *Dir.glob('libs/jruby-stdlib-*.jar') } if installed_jruby_stdlib
        log_action("Copying #{JRubyJars::core_jar_path} to libs") { FileUtils.cp JRubyJars::core_jar_path, "libs/jruby-core-#{new_jruby_version}.jar" }
        log_action("Copying #{JRubyJars::stdlib_jar_path} to libs") { FileUtils.cp JRubyJars::stdlib_jar_path, "libs/jruby-stdlib-#{new_jruby_version}.jar" }

        # project.properties + dx.jar/dexmaker only exist on the old Ant path.
        # Gradle handles dexing via AGP; skip both there.
        unless gradle_project
          unless File.read('project.properties') =~ /^dex.force.jumbo=/
            log_action('Setting JUMBO dex file format') do
              File.open('project.properties', 'a') { |f| f << "dex.force.jumbo=true\n" }
            end
          end

          log_action("Copying #{DX_JAR} to libs") do
            copier.copy 'libs'
          end

          reconfigure_jruby_libs(new_jruby_version)
        end

        puts "JRuby version is now: #{new_jruby_version}"
        true
      end

      def install_jruby_jars_gem(jruby_jars_version = ENV['JRUBY_JARS_VERSION'])
        if jruby_jars_version
          version_requirement = %{ -v "#{jruby_jars_version}"}
        end
        `gem list -i jruby-jars#{version_requirement}`
        unless $? == 0
          local_gem_dir = ENV['LOCAL_GEM_DIR'] || Dir.getwd
          local_gem_file = "#{local_gem_dir}/jruby-jars-#{jruby_jars_version}.gem"
          if File.exist?(local_gem_file)
            system "gem install -l #{local_gem_file} --no-document"
          else
            system "gem install -r jruby-jars#{version_requirement} --no-document"
          end
        end
        raise "install of jruby-jars failed with return code #$?" unless $? == 0
        Gem.refresh
      end

    end
  end
end

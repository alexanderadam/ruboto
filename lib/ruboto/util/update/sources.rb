require 'ruboto/util/build'

module Ruboto
  module Util
    module Update

      def update_assets(old_version = nil)
        puts "\nCopying assets:"
        weak_copier = Ruboto::Util::AssetCopier.new Ruboto::ASSETS, '.', false
        %w{.gitignore Rakefile}.each { |f| log_action(f) { weak_copier.copy f } }

        copier = Ruboto::Util::AssetCopier.new Ruboto::ASSETS, '.'
        %w{assets rakelib}.each do |f|
          log_action(f) { copier.copy f }
        end
      end

      def update_icons(force = nil)
        log_action('Copying icons') do
          Ruboto::Util::AssetCopier.new(Ruboto::ASSETS, '.', force).copy 'res/drawable/get_ruboto_core.png'
          icon_path = verify_manifest.elements['application'].attributes['android:icon']
          test_icon_path = verify_test_manifest.elements['application'].attributes['android:icon']
          Dir["#{Ruboto::ASSETS}/res/drawable*/ic_launcher.png"].each do |f|
            src_dir = f.slice(/res\/drawable.*\//)
            dest_file = icon_path.sub('@drawable/', src_dir) + '.png'
            if force || !File.exist?(dest_file)
              FileUtils.mkdir_p File.dirname(dest_file)
              FileUtils.cp(f, dest_file)
            end
            test_dest_file = 'test/' + test_icon_path.sub('@drawable/', src_dir) + '.png'
            if force || !File.exist?(test_dest_file)
              FileUtils.mkdir_p File.dirname(test_dest_file)
              FileUtils.cp(f, test_dest_file)
            end
          end
        end
      end

      def update_classes(old_version, force = nil)
        copier = Ruboto::Util::AssetCopier.new Ruboto::ASSETS, '.'
        log_action('Ruboto java classes') { copier.copy "#{JAVA_SRC_DIR}/org/ruboto/*.java" }
        log_action('Ruboto java test classes') { copier.copy "#{JAVA_SRC_DIR}/org/ruboto/test/*.java", 'test' }
        Dir["#{JAVA_SRC_DIR}/**/*.java"].each do |f|
          source_code = File.read(f)
          if source_code =~ /^\s*package\s+org.ruboto\s*;/
            next
          elsif source_code =~ /public class (.*?) extends org.ruboto.(?:EntryPoint|Ruboto)(Activity|BroadcastReceiver|Service) \{/
            subclass_name, class_name = $1, $2
            puts "Regenerating #{class_name} #{subclass_name}"
            generate_inheriting_file(class_name, subclass_name, verify_package)
          elsif source_code =~ /^\/\/ Generated Ruboto subclass with method base "(.*?)".*^\s*package\s+(\S+?)\s*;.*public\s+class\s+(\S+?)\s+extends\s+(.*?)\s*(?:implements\s+org.ruboto.RubotoComponent\s*)?\{/m
            method_base, package, subclass_name, class_name = $1, $2, $3, $4
            puts "Regenerating subclass #{package}.#{subclass_name}"
            generate_inheriting_file 'Class', subclass_name
            generate_subclass_or_interface(:package => package, :template => 'InheritingClass', :class => class_name,
                :name => subclass_name, :method_base => method_base, :force => force)
          end
        end
      end

      def update_core_classes(force = nil)
        generate_core_classes(class: 'all', method_base: 'on', method_include: '', method_exclude: '', force: force, implements: '')
        if File.exist?('ruboto.yml')
          sleep 1
          FileUtils.touch 'ruboto.yml'
        end
        Dir["#{SCRIPTS_DIR}/*_activity.rb"].each { |f| FileUtils.touch(f) }
        system 'rake ruboto_activity'
      end

      def read_ruboto_version
        version_file = File.expand_path("./#{SCRIPTS_DIR}/ruboto/version.rb")
        File.read(version_file).slice(/^\s*VERSION = '(.*?)'/, 1) if File.exist?(version_file)
      end

      def update_ruboto(force=nil)
        source_files_pattern = 'ruboto{.rb,/**/*}'
        new_sources_dir = Ruboto::GEM_ROOT + "/assets/#{SCRIPTS_DIR}"
        new_sources = Dir.chdir(new_sources_dir) { Dir[source_files_pattern] }.
            select { |f| !(File.directory?("#{new_sources_dir}/#{f}") || File.basename(f) == '.' || File.basename(f) == '..') }
        FileUtils.mkdir_p SCRIPTS_DIR
        old_sources = Dir.chdir("#{SCRIPTS_DIR}") { Dir[source_files_pattern] }.
            select { |f| !(File.directory?("#{SCRIPTS_DIR}/#{f}") || File.basename(f) == '.' || File.basename(f) == '..') }
        obsolete_sources = old_sources - new_sources - %w(ruboto/version.rb)
        obsolete_sources.each do |f|
          log_action("Deleting obsolete script #{f}") do
            FileUtils.rm_f f
          end
        end
        log_action('Copying ruboto/version.rb') do
          from = File.expand_path(Ruboto::GEM_ROOT + '/lib/ruboto/version.rb')
          to = File.expand_path("./#{SCRIPTS_DIR}/ruboto/version.rb")
          FileUtils.mkdir_p File.dirname(to)
          FileUtils.cp from, to
        end
        log_action('Copying additional ruboto script components') do
          new_sources.each do |from|
            to = File.expand_path(from, SCRIPTS_DIR)
            FileUtils.mkdir_p File.dirname(to)
            FileUtils.cp "#{new_sources_dir}/#{from}", to
          end
        end
      end

    end
  end
end

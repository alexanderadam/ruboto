require 'ruboto/util/build'

module Ruboto
  module Util
    module Update

      def reconfigure_jruby_libs(jruby_version)
        # AGP handles shrinking + dex on modern JRuby, so the legacy javac/jar
        # surgery below is a no-op. It also breaks against JRuby >= 9.4:
        # PosixShim#errno became a private ThreadLocal<Errno>, so the
        # overrides_below_24/OpenFile.java rewrite no longer compiles
        # ("errno has private access", "Errno cannot be converted to ThreadLocal<Errno>").
        if Gem::Version.new(jruby_version.to_s.tr('-', '.')) >= Gem::Version.new('9.4.0.0')
          return
        end
        reconfigure_jruby_core(jruby_version)
        reconfigure_dx_jar
      end

      # - Removes unneeded code from jruby-core
      # - Split into smaller jars that can be used separately
      # FIXME(uwe): Refactor to take a Gem::Version as the parameter.
      def reconfigure_jruby_core(jruby_core_version)
        Dir.chdir 'libs' do
          jruby_core = Dir['jruby-core-*.jar'][-1]
          log_action("Removing unneeded classes from #{jruby_core}") do
            FileUtils.rm_rf 'tmp'
            Dir.mkdir 'tmp'
            Dir.chdir 'tmp' do
              FileUtils.move "../#{jruby_core}", '.'
              `jar -xf #{jruby_core}`
              raise "Unpacking jruby-core jar failed: #$?" unless $? == 0
              File.delete jruby_core
              gem_version = Gem::Version.new(jruby_core_version.to_s.tr('-', '.'))

              puts "gem_version: #{gem_version.inspect}"

              if gem_version >= Gem::Version.new('10.0.0.0')
                #noinspection RubyLiteralArrayInspection
                excluded_core_packages = [
                    'META-INF',
                    'com/headius/options/example',
                    'com/kenai/constantine',
                    'com/kenai/jffi',
                    'com/kenai/jnr/x86asm',
                    'com/martiansoftware',
                    'jni',
                    'jnr/constants/platform/darwin',
                    'jnr/constants/platform/fake',
                    'jnr/constants/platform/freebsd',
                    'jnr/constants/platform/openbsd',
                    'jnr/ffi/annotations',
                    'jnr/ffi/byref',
                    'jnr/ffi/mapper',
                    'jnr/ffi/provider',
                    'jnr/ffi/util',
                    'jnr/ffi/Struct$*',
                    'jnr/ffi/types',
                    'jnr/posix/Aix*',
                    'jnr/posix/FreeBSD*',
                    'jnr/posix/MacOS*',
                    'jnr/posix/OpenBSD*',
                    'jnr/x86asm',
                    'org/jruby/ant',
                    'org/jruby/embed/bsf',
                    'org/jruby/embed/jsr223',
                    'org/jruby/embed/osgi',
                    'org/jruby/ext/ffi/Enums*',
                    'org/jruby/javasupport/bsf',
                ]
              elsif gem_version >= Gem::Version.new('9.2.0.0')
                #noinspection RubyLiteralArrayInspection
                excluded_core_packages = [

                    # FIXME(uwe): Exclude these packages?
                    # '**/*Darwin*',
                    # '**/*Solaris*',
                    # '**/*windows*',
                    # '**/*Windows*',
                    # EMXIF

                    'META-INF',
                    # 'com/headius',
                    # 'com/headius/invokebinder',
                    'com/headius/options/example',
                    'com/kenai/constantine',
                    'com/kenai/jffi',
                    'com/kenai/jnr/x86asm',
                    'com/martiansoftware',
                    'jni',
                    'jnr/constants/platform/darwin',
                    'jnr/constants/platform/fake',
                    'jnr/constants/platform/freebsd',
                    'jnr/constants/platform/openbsd',
                    # 'jnr/enxio',
                    'jnr/ffi/annotations',
                    'jnr/ffi/byref',
                    'jnr/ffi/mapper',
                    'jnr/ffi/provider',
                    'jnr/ffi/util',
                    'jnr/ffi/Struct$*',
                    'jnr/ffi/types',
                    # 'jnr/netdb',
                    'jnr/posix/Aix*',
                    'jnr/posix/FreeBSD*',
                    'jnr/posix/MacOS*',
                    'jnr/posix/OpenBSD*',
                    'jnr/x86asm',
                    'org/jruby/ant',
                    # 'org/jruby/compiler',      # Needed for initialization, but should not be necessary
                    # 'org/jruby/compiler/impl', # Needed for initialization, but should not be necessary
                    'org/jruby/embed/bsf',
                    'org/jruby/embed/jsr223',
                    'org/jruby/embed/osgi',
                    'org/jruby/ext/ffi/Enums*',
                    # 'org/jruby/ext/tracepoint',
                    'org/jruby/javasupport/bsf',
                    # 'org/jruby/management', # should be excluded
                    # 'org/jruby/runtime/invokedynamic', # Should be excluded
                    # 'org/jruby/runtime/opto',              # What is this?
                    # 'org/jruby/runtime/opto/OptoFactory*', # What is this?
                ]
              elsif gem_version >= Gem::Version.new('9.1.11.0.SNAPSHOT')
                #noinspection RubyLiteralArrayInspection
                excluded_core_packages = [

                    # FIXME(uwe): Exclude these packages?
                    # '**/*Darwin*',
                    # '**/*Solaris*',
                    # '**/*windows*',
                    # '**/*Windows*',
                    # EMXIF

                    'META-INF',
                    # 'com/headius',
                    # 'com/headius/invokebinder',
                    'com/headius/options/example',
                    'com/kenai/constantine',
                    'com/kenai/jffi',
                    'com/kenai/jnr/x86asm',
                    'com/martiansoftware',
                    'jni',
                    'jnr/constants/platform/darwin',
                    'jnr/constants/platform/fake',
                    'jnr/constants/platform/freebsd',
                    'jnr/constants/platform/openbsd',
                    # 'jnr/enxio',
                    'jnr/ffi/annotations',
                    'jnr/ffi/byref',
                    'jnr/ffi/mapper',
                    'jnr/ffi/provider',
                    'jnr/ffi/util',
                    'jnr/ffi/Struct$*',
                    'jnr/ffi/types',
                    # 'jnr/netdb',
                    'jnr/posix/Aix*',
                    'jnr/posix/FreeBSD*',
                    'jnr/posix/MacOS*',
                    'jnr/posix/OpenBSD*',
                    'jnr/x86asm',
                    'org/jruby/ant',
                    # 'org/jruby/compiler',      # Needed for initialization, but should not be necessary
                    # 'org/jruby/compiler/impl', # Needed for initialization, but should not be necessary
                    'org/jruby/embed/bsf',
                    'org/jruby/embed/jsr223',
                    'org/jruby/embed/osgi',
                    'org/jruby/ext/ffi/Enums*',
                    # 'org/jruby/ext/tracepoint',
                    'org/jruby/javasupport/bsf',
                    # 'org/jruby/management', # should be excluded
                    # 'org/jruby/runtime/invokedynamic', # Should be excluded
                    # 'org/jruby/runtime/opto',              # What is this?
                    # 'org/jruby/runtime/opto/OptoFactory*', # What is this?
                ]
              elsif gem_version >= Gem::Version.new('9.0.0.0.SNAPSHOT')
                raise "Unsupported jruby-jars version: #{gem_version}"
              else
                raise "Unsupported JRuby version: #{jruby_core_version.inspect}."
              end

              puts "remove packages..."

              excluded_core_packages.each do |i|
                if File.directory? i
                  FileUtils.remove_dir(i, true) rescue puts "Failed to remove package: #{i} (#{$!})"
                elsif Dir.glob(i, File::FNM_CASEFOLD).each { |f| FileUtils.rm_rf f }.empty?
                  print "exclude pattern #{i.inspect} found no files..."
                end
              end

              # FIXME(uwe):  Add a Ruboto.yml config for this if it works
              # Reduces the installation footprint, but also reduces performance and increases stack
              # FIXME(uwe):  Measure the performance change
              if ENV['STRIP_INVOKERS']
                invokers = Dir['**/*$INVOKER$*.class']
                if invokers.size > 0
                  print "Removing invokers(#{invokers.size})..."
                  FileUtils.rm invokers
                end
                populators = Dir['**/*$POPULATOR.class']
                if populators.size > 0
                  print "Removing populators(#{populators.size})..."
                  FileUtils.rm populators
                end
              end

              # Uncomment this section to get a jar for each top level package in the core
              #Dir['**/*'].select{|f| !File.directory?(f)}.map{|f| File.dirname(f)}.uniq.sort.reverse.each do |dir|
              #  `jar -cf ../jruby-core-#{dir.gsub('/', '.')}-#{jruby_core_version}.jar #{dir}`
              #  FileUtils.rm_rf dir
              #end

              # Add our proxy class factory.  Prefer the requested target platform.
              platforms_dir = "#{ANDROID_HOME.gsub("\\", '/')}/platforms"
              target_level = project_api_level.to_s[/android-(\d+)/, 1]
              requested_jar = "#{platforms_dir}/android-#{target_level}/android.jar" if target_level
              if requested_jar && File.exist?(requested_jar)
                android_jar = requested_jar
              else
                android_jar = Dir["#{platforms_dir}/android-*/android.jar"]
                    .sort_by { |p| p[/android-(\d+)/, 1].to_i }.last
                puts "warning: android-#{target_level} not installed, using #{android_jar}" if target_level && android_jar
              end

              puts "android_jar: #{android_jar.inspect}"

              unless android_jar
                puts
                puts '*' * 80
                puts "    Could not find any Android platforms in #{ANDROID_HOME}/platforms."
                puts '    At least one Android Platform SDK must be installed to compile the Ruboto classes.'
                puts '    Please install an Android Platform SDK using the "android" package manager.'
                puts '*' * 80
                puts
                exit 1
              end
              android_jar.gsub!(File::SEPARATOR, File::ALT_SEPARATOR || File::SEPARATOR)
              class_path = ['.', "#{Ruboto::ASSETS}/libs/#{DX_JAR}", "#{Ruboto::ASSETS}/libs/#{DEXMAKER_JAR}"]
                  .join(File::PATH_SEPARATOR).gsub(File::SEPARATOR, File::ALT_SEPARATOR || File::SEPARATOR)
              source_dirs = "#{Ruboto::GEM_ROOT}/lib/*.java"
              # TODO(uwe): Remove when we stop supporting Android 6.0 and below
              if project_api_level.to_i < 24
                source_dirs << " #{Ruboto::GEM_ROOT}/lib/overrides_below_24/*.java"
              end
              # ODOT
              sources = source_dirs.gsub(File::SEPARATOR, File::ALT_SEPARATOR || File::SEPARATOR)
              puts "javac -source 1.8 -target 1.8 -cp #{class_path} -bootclasspath #{android_jar} -d . #{sources}"
              `javac -source 1.8 -target 1.8 -cp #{class_path} -bootclasspath #{android_jar} -d . #{sources}`
              raise 'Compile failed' unless $? == 0

              `jar -cf ..#{File::ALT_SEPARATOR || File::SEPARATOR}#{jruby_core} .`
              raise "Creating repackaged jruby-core jar failed: #$?" unless $? == 0
            end
            FileUtils.remove_dir 'tmp', true
          end
        end
      end

      def reconfigure_dx_jar
        Dir.chdir 'libs' do
          log_action("Removing unneeded classes from #{DX_JAR}") do
            FileUtils.rm_rf 'tmp'
            Dir.mkdir 'tmp'
            Dir.chdir 'tmp' do
              FileUtils.move "../#{DX_JAR}", '.'
              `jar -xf #{DX_JAR}`
              raise "Unpacking #{DX_JAR} jar failed: #$?" unless $? == 0
              File.delete DX_JAR
              #noinspection RubyLiteralArrayInspection
              excluded_core_packages = [
                  'com/android/dx/command',
                  # 'com/android/dx/ssa', # Tests run OK without this package, but we may loose some optimizations.
                  'junit',
              ]
              excluded_core_packages.each do |i|
                FileUtils.remove_dir(i, true) rescue puts "Failed to remove package: #{i} (#{$!})"
              end
              `jar -cf ../#{DX_JAR} .`
              raise "Creating repackaged #{DX_JAR} failed: #$?" unless $? == 0
            end
            FileUtils.remove_dir 'tmp', true
          end
        end
      end

    end
  end
end

require 'minitest/autorun'
$LOAD_PATH.unshift File.expand_path('../../lib', __dir__)
require 'tmpdir'
require 'fileutils'

# end-to-end smoke: run `ruboto gen app` then `./gradlew assembleDebug`
# and check the apk dropped where we expect. heavy. only runs when
# ANDROID_HOME and a real java are present, so it's safe to keep in
# the default suite as a skip.
class GenAppAssembleTest < Minitest::Test
    REPO_ROOT = File.expand_path('../..', __dir__)
    RUBOTO_BIN = File.join(REPO_ROOT, 'bin', 'ruboto')

    def setup
        @tmpdir = Dir.mktmpdir('ruboto_smoke_')
        @origdir = Dir.pwd
        Dir.chdir(@tmpdir)
    end

    def teardown
        Dir.chdir(@origdir) if @origdir
        FileUtils.rm_rf(@tmpdir) if @tmpdir && File.directory?(@tmpdir)
    end

    def test_gen_app_then_assemble_debug
        skip 'ANDROID_HOME not set' unless ENV['ANDROID_HOME'] && !ENV['ANDROID_HOME'].empty?
        skip 'java not on PATH' unless system('which java > /dev/null 2>&1')

        app_name = 'SmokeApp'
        pkg = 'org.ruboto.smoke'

        gen_cmd = "ruby -I#{REPO_ROOT}/lib #{RUBOTO_BIN} gen app " \
                  "--package #{pkg} --name #{app_name} --target android-36"
        assert system(gen_cmd), "ruboto gen app failed: #{gen_cmd}"
        assert File.directory?(app_name), "expected #{app_name} directory after gen"

        Dir.chdir(app_name) do
            assert File.executable?('./gradlew'), 'gradlew not executable'
            assert system('./gradlew assembleDebug --no-daemon -q'),
                   'gradlew assembleDebug failed'
            apk = 'app/build/outputs/apk/debug/app-debug.apk'
            assert File.exist?(apk), "expected apk at #{apk}"
        end
    end
end

require 'ruboto/sdk_versions'
require 'ruboto/util/verify'
require 'ruboto/util/setup/os_paths'
require 'ruboto/util/setup/downloader'
require 'ruboto/util/setup/tool_detect'
require 'ruboto/util/setup/java_install'
require 'ruboto/util/setup/installer'
require 'ruboto/util/setup/path_config'

module Ruboto
  module Util
    module Setup
      include Ruboto::Util::Verify
      include OsPaths
      include Downloader
      include ToolDetect
      include JavaInstall
      include Installer
      include PathConfig

      REPOSITORY_BASE = 'http://dl-ssl.google.com/android/repository'
      REPOSITORY_URL = "#{REPOSITORY_BASE}/repository-10.xml"
      SDK_DOWNLOAD_PAGE = 'https://developer.android.com/studio/index.html'

      MAC_OS_X = 'macosx'
      WINDOWS = 'windows'
      LINUX = 'linux'

      RUBOTO_GEM_ROOT = File.expand_path '../../../..', __FILE__

      def setup_ruboto(accept_all, api_levels = [SdkVersions::DEFAULT_TARGET_SDK])
        @platform_sdk_loc = {}
        api_levels = [project_api_level, *api_levels].compact.uniq
        install_all(accept_all, api_levels) unless check_all(api_levels)
        config_path(accept_all)
      end
    end
  end
end

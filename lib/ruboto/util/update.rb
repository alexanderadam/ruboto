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
require 'ruboto/util/update/jruby_install'

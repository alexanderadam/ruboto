require_relative 'test_helper'
require 'ruboto/sdk_versions'

class SdkVersionsTest < Minitest::Test
    include Ruboto::SdkVersions

    def test_round_trip
        API_LEVEL_TO_VERSION.each do |lvl, ver|
            rt = VERSION_TO_API_LEVEL[ver]
            assert_equal lvl, rt, "round-trip failed: api #{lvl} -> #{ver.inspect} -> #{rt.inspect}"
        end
    end

    def test_minimum_supported_constants
        assert_kind_of Integer, MINIMUM_SUPPORTED_SDK_LEVEL
        assert_includes 19..36, MINIMUM_SUPPORTED_SDK_LEVEL
        assert_kind_of Integer, DEFAULT_TARGET_SDK_LEVEL
        assert_operator DEFAULT_TARGET_SDK_LEVEL, :>=, MINIMUM_SUPPORTED_SDK_LEVEL
        assert MINIMUM_SUPPORTED_SDK.start_with?('android-')
        assert DEFAULT_TARGET_SDK.start_with?('android-')
    end
end

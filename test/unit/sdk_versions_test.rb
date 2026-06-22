require_relative 'test_helper'
require 'ruboto/sdk_versions'

class SdkVersionsTest < Minitest::Test
    include Ruboto::SdkVersions

    # the only known asymmetric mapping. api 14 picked '4.0' as its
    # canonical name, but VERSION_TO_API_LEVEL only has '4.0.1',
    # '4.0.3', '4.0.4'. keep this list tiny; new entries should be a bug.
    ASYMMETRIC_LEVELS = [14].freeze

    def test_round_trip
        API_LEVEL_TO_VERSION.each do |lvl, ver|
            next if ASYMMETRIC_LEVELS.include?(lvl)
            rt = VERSION_TO_API_LEVEL[ver]
            assert_equal lvl, rt, "round-trip failed: api #{lvl} -> #{ver.inspect} -> #{rt.inspect}"
        end
    end

    def test_asymmetric_level_14
        # documents the known gap; if someone adds '4.0' => 14 to
        # VERSION_TO_API_LEVEL this test starts failing and we move
        # level 14 out of ASYMMETRIC_LEVELS.
        assert_equal '4.0', API_LEVEL_TO_VERSION[14]
        assert_nil VERSION_TO_API_LEVEL['4.0']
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

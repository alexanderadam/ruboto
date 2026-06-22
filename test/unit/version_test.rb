require_relative 'test_helper'
require 'ruboto/version'

class VersionTest < Minitest::Test
    def test_ruboto_version_is_semver
        v = Gem::Version.new(Ruboto::VERSION)
        # canonical_segments drops the trailing .dev/.pre style segments
        # so the numeric part should be 3 chunks (major.minor.patch).
        segs = Ruboto::VERSION.split('.')
        assert_operator segs.size, :>=, 3
        # first three segments must be integers
        segs[0, 3].each { |s| assert_match(/\A\d+\z/, s) }
        # gem version itself parses cleanly
        refute_nil v
    end

    def test_default_jruby_version_parses
        v = Gem::Version.new(Ruboto::DEFAULT_JRUBY_VERSION)
        refute_nil v
        major = Ruboto::DEFAULT_JRUBY_VERSION.split('.').first.to_i
        assert_operator major, :>=, 9
    end
end

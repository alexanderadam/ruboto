require_relative 'test_helper'

class GemspecTest < Minitest::Test
    GEMSPEC_PATH = File.expand_path('../../ruboto.gemspec', __dir__)

    def test_gemspec_loads
        spec = Gem::Specification.load(GEMSPEC_PATH)
        refute_nil spec, 'ruboto.gemspec failed to load'
        assert_equal 'ruboto', spec.name
    end

    def test_runtime_deps_bounded
        spec = Gem::Specification.load(GEMSPEC_PATH)
        refute_nil spec
        spec.runtime_dependencies.each do |dep|
            reqs = dep.requirement.requirements # array of [op, Gem::Version]
            ops = reqs.map(&:first)
            # acceptable: a pessimistic ~> alone, or any combination
            # containing an upper bound (<, <=, ~>). a lone >= is not ok.
            has_upper = ops.any? { |op| %w[< <= ~>].include?(op) }
            assert has_upper, "runtime dep #{dep.name} has no upper bound: #{reqs.inspect}"
        end
    end
end

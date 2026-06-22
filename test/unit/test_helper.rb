# device-free unit tests
# this helper intentionally does NOT load test/test_helper.rb,
# which calls adb wait-for-device at load time.
require 'minitest/autorun'
$LOAD_PATH.unshift File.expand_path('../../lib', __dir__)

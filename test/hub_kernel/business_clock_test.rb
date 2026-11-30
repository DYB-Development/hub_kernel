require "test_helper"
require "hub_kernel/business_clock"

module HubKernel
  class BusinessClockTest < ActiveSupport::TestCase
    teardown do
      HubKernel.time_zone_reader = nil
    end

    test "the business time zone is what the host's reader answers" do
      HubKernel.time_zone_reader = -> { "America/Chicago" }

      assert_equal "America/Chicago", HubKernel.time_zone
    end

    test "reading the business time zone before the host set a reader says it is not wired" do
      assert_raises(HubKernel::UnwiredPortError, match: "hub_kernel's business time zone is not wired") { HubKernel.time_zone }
    end
  end
end

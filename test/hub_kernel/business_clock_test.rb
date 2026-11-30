require "test_helper"
require "hub_kernel/business_clock"
require "hub_kernel/ports"

module HubKernel
  class BusinessClockTest < ActiveSupport::TestCase
    include ActiveSupport::Testing::TimeHelpers

    module Scheduling
      extend HubKernel::Ports
    end

    module Rostering
      extend HubKernel::Ports

      port :time_zone_reader, as: :time_zone
    end

    teardown do
      HubKernel.time_zone_reader = nil
      Rostering.time_zone_reader = nil
    end

    test "the business time zone is what the host's reader answers" do
      HubKernel.time_zone_reader = -> { "America/Chicago" }

      assert_equal "America/Chicago", HubKernel.time_zone
    end

    test "a change to the host's setting is read on the next call" do
      setting = "America/Chicago"
      HubKernel.time_zone_reader = -> { setting }
      HubKernel.time_zone
      setting = "Asia/Tokyo"

      assert_equal "Asia/Tokyo", HubKernel.time_zone
    end

    test "reading the business time zone before the host set a reader says it is not wired" do
      assert_raises(HubKernel::UnwiredPortError, match: "hub_kernel's business time zone is not wired") { HubKernel.time_zone }
    end

    test "today is the date in the business time zone, not in UTC" do
      HubKernel.time_zone_reader = -> { "America/Chicago" }

      travel_to Time.utc(2026, 3, 10, 3, 0) do
        assert_equal Date.new(2026, 3, 9), HubKernel.today
      end
    end

    test "a hub answers the business time zone the host set" do
      HubKernel.time_zone_reader = -> { "America/Chicago" }

      assert_equal "America/Chicago", Scheduling.time_zone
    end

    test "a hub answers today's date in the business time zone" do
      HubKernel.time_zone_reader = -> { "America/Chicago" }

      travel_to Time.utc(2026, 3, 10, 3, 0) do
        assert_equal Date.new(2026, 3, 9), Scheduling.today
      end
    end

    test "a hub that declares its own time zone port gives today's date in its own zone" do
      HubKernel.time_zone_reader = -> { "UTC" }
      Rostering.time_zone_reader = -> { "America/Chicago" }

      travel_to Time.utc(2026, 3, 10, 3, 0) do
        assert_equal Date.new(2026, 3, 9), Rostering.today
      end
    end
  end
end

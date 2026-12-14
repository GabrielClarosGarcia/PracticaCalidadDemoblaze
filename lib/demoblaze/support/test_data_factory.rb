# frozen_string_literal: true

require 'securerandom'

module Demoblaze
  module Support
    class TestDataFactory
      def initialize(clock: Time, random: SecureRandom)
        @clock = clock
        @random = random
      end

      def unique_username(prefix:)
        normalized = prefix.to_s.strip
        raise ArgumentError, 'prefix must not be blank' if normalized.empty?

        timestamp = @clock.now.utc.strftime('%Y%m%d%H%M%S')
        "#{normalized}_#{timestamp}_#{@random.hex(3)}"
      end
    end
  end
end

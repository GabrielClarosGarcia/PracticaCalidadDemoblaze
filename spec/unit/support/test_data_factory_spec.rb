# frozen_string_literal: true

require 'spec_helper'
require_relative '../../../lib/demoblaze/support/test_data_factory'

RSpec.describe Demoblaze::Support::TestDataFactory do
  let(:fixed_time) { Time.utc(2026, 12, 13, 22, 30, 45) }
  let(:clock_double) { double('Clock', now: fixed_time) }
  let(:random_double) { double('Random', hex: 'a1b2c3') }

  subject(:factory) { described_class.new(clock: clock_double, random: random_double) }

  describe '#unique_username' do
    it 'generates a deterministic unique username using injected clock and random' do
      result = factory.unique_username(prefix: 'gabriel.qa')

      expect(result).to eq('gabriel.qa_20261213223045_a1b2c3')
      expect(random_double).to have_received(:hex).with(3)
    end

    it 'fails fast when prefix is nil or blank' do
      expect { factory.unique_username(prefix: nil) }.to raise_error(ArgumentError, /prefix/i)
      expect { factory.unique_username(prefix: '   ') }.to raise_error(ArgumentError, /prefix/i)
    end
  end
end

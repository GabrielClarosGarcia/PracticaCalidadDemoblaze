# frozen_string_literal: true

require 'spec_helper'
require 'capybara'
require 'json'
require 'stringio'
require 'tmpdir'
require_relative '../../../lib/demoblaze/support/failure_reporter'

RSpec.describe Demoblaze::Support::FailureReporter do
  let(:fixed_time) { Time.utc(2026, 12, 14, 17, 30, 45) }
  let(:clock) { class_double(Time, now: fixed_time) }
  let(:output) { StringIO.new }

  describe '#initialize' do
    it 'raises ArgumentError when screenshots_dir is blank' do
      expect { described_class.new(screenshots_dir: '   ') }
        .to raise_error(ArgumentError, /screenshots_dir/)
    end

    it 'raises ArgumentError when screenshots_dir is nil' do
      expect { described_class.new(screenshots_dir: nil) }
        .to raise_error(ArgumentError, /screenshots_dir/)
    end
  end

  describe '#report' do
    it 'returns nil without side effects when scenario passed' do
      Dir.mktmpdir do |dir|
        screenshots_dir = File.join(dir, 'screenshots')
        reporter = described_class.new(screenshots_dir: screenshots_dir, clock: clock, output: output)
        scenario = double('Scenario', failed?: false)
        session = instance_double(Capybara::Session)
        attachments = []

        result = reporter.report(
          scenario: scenario,
          session: session,
          last_page_action: 'HomePage#open',
          attach_callback: ->(data, mime) { attachments << [data, mime] }
        )

        expect(result).to be_nil
        expect(Dir.exist?(screenshots_dir)).to be(false)
        expect(output.string).to be_empty
        expect(attachments).to be_empty
      end
    end

    it 'captures screenshot, attaches artifacts and emits 6-key JSON context on failure (QA-19, QA-20)' do
      Dir.mktmpdir do |dir|
        screenshots_dir = File.join(dir, 'reports/screenshots')
        reporter = described_class.new(screenshots_dir: screenshots_dir, clock: clock, output: output)
        scenario = double(
          'Scenario',
          failed?: true,
          name: 'Return to the first catalog page (Page 1)!',
          exception: StandardError.new('expected true, got false')
        )
        session = instance_double(Capybara::Session, current_url: 'https://www.demoblaze.com/')
        expected_path = File.join(screenshots_dir, 'return_to_the_first_catalog_page_page_1_20261214_173045.png')

        expect(session).to receive(:save_screenshot).with(expected_path)

        attachments = []
        context = reporter.report(
          scenario: scenario,
          session: session,
          last_page_action: 'HomePage#click_previous_page',
          attach_callback: ->(data, mime) { attachments << [data, mime] }
        )

        expected_keys = %w[timestamp scenario_name status current_url last_page_action error_message]
        expect(context.keys).to eq(expected_keys)
        expect(context).to include(
          'timestamp' => '2026-12-14T17:30:45Z',
          'scenario_name' => 'Return to the first catalog page (Page 1)!',
          'status' => 'FAILED',
          'current_url' => 'https://www.demoblaze.com/',
          'last_page_action' => 'HomePage#click_previous_page',
          'error_message' => 'expected true, got false'
        )

        emitted = JSON.parse(output.string.lines.last)
        expect(emitted).to eq(context)
        expect(attachments.first).to eq([expected_path, 'image/png'])
        expect(attachments.last.last).to eq('text/plain')
        expect(JSON.parse(attachments.last.first)).to eq(context)
      end
    end

    it 'stays resilient when save_screenshot and current_url raise driver errors (QA-21)' do
      Dir.mktmpdir do |dir|
        screenshots_dir = File.join(dir, 'reports/screenshots')
        reporter = described_class.new(screenshots_dir: screenshots_dir, clock: clock, output: output)
        scenario = double('Scenario', failed?: true, name: 'Broken browser', exception: nil)
        session = instance_double(Capybara::Session)

        allow(session).to receive(:save_screenshot).and_raise(StandardError, 'driver disconnected')
        allow(session).to receive(:current_url).and_raise(StandardError, 'window already closed')

        attachments = []
        context = nil

        expect do
          context = reporter.report(
            scenario: scenario,
            session: session,
            last_page_action: nil,
            attach_callback: ->(data, mime) { attachments << [data, mime] }
          )
        end.not_to raise_error

        expect(context).to include(
          'current_url' => 'unavailable',
          'last_page_action' => 'none',
          'error_message' => 'Unknown failure'
        )
        expect(output.string).to include('driver disconnected')
        expect(attachments.map(&:last)).to eq(['text/plain'])
      end
    end

    it 'truncates overly long scenario names to keep screenshot filenames bounded' do
      Dir.mktmpdir do |dir|
        screenshots_dir = File.join(dir, 'screenshots')
        reporter = described_class.new(screenshots_dir: screenshots_dir, clock: clock, output: output)
        long_name = "Scenario #{'very_long_segment_' * 10}"
        scenario = double('Scenario', failed?: true, name: long_name, exception: StandardError.new('boom'))
        session = instance_double(Capybara::Session, current_url: 'https://www.demoblaze.com/')

        captured_path = nil
        allow(session).to receive(:save_screenshot) { |path| captured_path = path }

        reporter.report(scenario: scenario, session: session, last_page_action: 'HomePage#open')

        basename = File.basename(captured_path, '.png')
        slug = basename.sub(/_\d{8}_\d{6}\z/, '')
        expect(slug.length).to be <= 80
      end
    end
  end
end

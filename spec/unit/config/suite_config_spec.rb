# frozen_string_literal: true

require 'spec_helper'
require 'tmpdir'
require_relative '../../../lib/demoblaze/config/suite_config'

RSpec.describe Demoblaze::Config::SuiteConfig do
  let(:config_path) { File.expand_path('../../../config/test_config.yml', __dir__) }

  describe '.load' do
    it 'loads valid defaults from config/test_config.yml' do
      config = described_class.load(path: config_path, env: {})

      expect(config.base_url).to eq('https://www.demoblaze.com')
      expect(config.browser).to eq('chrome')
      expect(config.headless).to be(false)
      expect(config.max_wait_time).to eq(10.0)
      expect(config.driver_name).to eq(:demoblaze_chrome)
      expect(config).to be_frozen
    end

    it 'applies environment variable overrides' do
      env = {
        'BASE_URL' => 'https://staging.demoblaze.com',
        'BROWSER' => 'chrome',
        'HEADLESS' => 'true',
        'MAX_WAIT_TIME' => '7'
      }
      config = described_class.load(path: config_path, env: env)

      expect(config.base_url).to eq('https://staging.demoblaze.com')
      expect(config.headless).to be(true)
      expect(config.max_wait_time).to eq(7.0)
      expect(config.driver_name).to eq(:demoblaze_chrome_headless)
    end

    it 'fails fast when YAML config file does not exist' do
      expect do
        described_class.load(path: '/tmp/nonexistent_suite_config.yml', env: {})
      end.to raise_error(Demoblaze::Config::ConfigurationError, /not found/i)
    end

    it 'fails fast when YAML content is not a Hash' do
      Dir.mktmpdir do |dir|
        bad_file = File.join(dir, 'bad.yml')
        File.write(bad_file, "- just\n- a list\n")

        expect do
          described_class.load(path: bad_file, env: {})
        end.to raise_error(Demoblaze::Config::ConfigurationError, /mapping/i)
      end
    end

    it 'fails fast when BASE_URL is empty or invalid' do
      expect do
        described_class.load(path: config_path, env: { 'BASE_URL' => '' })
      end.to raise_error(Demoblaze::Config::ConfigurationError, /base_url/i)

      expect do
        described_class.load(path: config_path, env: { 'BASE_URL' => 'ftp://invalid.local' })
      end.to raise_error(Demoblaze::Config::ConfigurationError, /base_url/i)
    end

    it 'fails fast when MAX_WAIT_TIME is <= 0, > 10, or non-numeric' do
      ['0', '-2', '15', 'abc'].each do |invalid_wait|
        expect do
          described_class.load(path: config_path, env: { 'MAX_WAIT_TIME' => invalid_wait })
        end.to raise_error(Demoblaze::Config::ConfigurationError, /max_wait_time/i)
      end
    end

    it 'fails fast when BROWSER is unsupported or HEADLESS is invalid' do
      expect do
        described_class.load(path: config_path, env: { 'BROWSER' => 'safari' })
      end.to raise_error(Demoblaze::Config::ConfigurationError, /browser/i)

      expect do
        described_class.load(path: config_path, env: { 'HEADLESS' => 'maybe' })
      end.to raise_error(Demoblaze::Config::ConfigurationError, /headless/i)
    end
  end
end

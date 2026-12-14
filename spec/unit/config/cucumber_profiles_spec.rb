# frozen_string_literal: true

require 'spec_helper'
require 'erb'
require 'yaml'

RSpec.describe 'Cucumber execution profiles (QA-24)' do
  let(:suite_root) { File.expand_path('../../..', __dir__) }
  let(:profiles) do
    raw = File.read(File.join(suite_root, 'cucumber.yml'))
    YAML.safe_load(ERB.new(raw).result)
  end

  it 'defines default, headless, and ci profiles with HTML and JSON structured reports' do
    expect(profiles.keys).to contain_exactly('default', 'headless', 'ci')

    profiles.each_value do |flags|
      expect(flags).to include('--format html --out reports/cucumber_report.html')
      expect(flags).to include('--format json --out reports/cucumber_report.json')
      expect(flags).to include('BROWSER=chrome')
    end
  end

  it 'enforces zero retries on default (headed) and headless profiles' do
    expect(profiles['default']).to include('HEADLESS=false')
    expect(profiles['default']).not_to include('--retry')

    expect(profiles['headless']).to include('HEADLESS=true')
    expect(profiles['headless']).not_to include('--retry')
  end

  it 'enforces headless mode with bounded --retry 1 on ci profile' do
    expect(profiles['ci']).to include('HEADLESS=true')
    expect(profiles['ci']).to include('--retry 1')
  end
end

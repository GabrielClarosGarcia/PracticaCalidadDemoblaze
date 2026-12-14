# frozen_string_literal: true

require 'spec_helper'
require 'fileutils'
require 'tmpdir'
require_relative '../../lib/demoblaze/architecture/fitness_checker'

RSpec.describe 'Architecture Fitness Functions' do
  let(:suite_root) { File.expand_path('../..', __dir__) }
  let(:checker) { Demoblaze::Architecture::FitnessChecker.new(root: suite_root) }

  describe 'synthetic rule enforcement (QA-06)' do
    it 'flags direct Capybara DOM calls in step definitions' do
      Dir.mktmpdir do |dir|
        bad_step = File.join(dir, 'features/step_definitions/bad_steps.rb')
        FileUtils.mkdir_p(File.dirname(bad_step))
        File.write(bad_step, "When('bad') do\n  find('#login2').click\nend\n")

        violations = Demoblaze::Architecture::FitnessChecker.new(root: dir).scan_paths(
          paths: [bad_step],
          rule_name: :step_dom_boundary
        )

        expect(violations).not_to be_empty
        expect(violations.first).to include('step_dom_boundary', 'bad_steps.rb:2')
      end
    end

    it 'flags raw sleep calls in Ruby code' do
      Dir.mktmpdir do |dir|
        bad_file = File.join(dir, 'lib/bad.rb')
        FileUtils.mkdir_p(File.dirname(bad_file))
        File.write(bad_file, "def slow\n  sleep 1\nend\n")

        violations = Demoblaze::Architecture::FitnessChecker.new(root: dir).scan_paths(
          paths: [bad_file],
          rule_name: :no_sleep
        )

        expect(violations).not_to be_empty
        expect(violations.first).to include('no_sleep', 'bad.rb:2')
      end
    end

    it 'flags CSS and XPath selectors inside Gherkin feature files' do
      Dir.mktmpdir do |dir|
        bad_feature = File.join(dir, 'features/bad.feature')
        FileUtils.mkdir_p(File.dirname(bad_feature))
        File.write(bad_feature, "Feature: Bad\n  Scenario: Leak\n    When I click #login2\n")

        violations = Demoblaze::Architecture::FitnessChecker.new(root: dir).scan_paths(
          paths: [bad_feature],
          rule_name: :gherkin_no_selectors
        )

        expect(violations).not_to be_empty
        expect(violations.first).to include('gherkin_no_selectors', 'bad.feature:3')
      end
    end

    it 'flags classic Singletons and global variables' do
      Dir.mktmpdir do |dir|
        bad_file = File.join(dir, 'lib/global.rb')
        FileUtils.mkdir_p(File.dirname(bad_file))
        File.write(bad_file, "class Bad\n  include Singleton\n  $state = 1\nend\n")

        violations = Demoblaze::Architecture::FitnessChecker.new(root: dir).scan_paths(
          paths: [bad_file],
          rule_name: :no_singletons_or_globals
        )

        expect(violations.size).to eq(2)
        expect(violations.first).to include('no_singletons_or_globals', 'global.rb:2')
      end
    end
  end

  describe 'live repository enforcement (100% migrated, zero allowlist — QA-17)' do
    it 'enforces POM boundary across 100% of step definitions (REQ-04, NFR-05)' do
      step_files = Dir.glob(File.join(suite_root, 'features/step_definitions/**/*.rb'))
      violations = checker.scan_paths(paths: step_files, rule_name: :step_dom_boundary)

      expect(violations).to be_empty, "POM boundary violations:\n#{violations.join("\n")}"
    end

    it 'forbids raw sleep calls across 100% of lib and features (NFR-02, NFR-05)' do
      ruby_files = Dir.glob(File.join(suite_root, '{lib,features}/**/*.rb'))
      violations = checker.scan_paths(paths: ruby_files, rule_name: :no_sleep)

      expect(violations).to be_empty, "Forbidden sleep calls:\n#{violations.join("\n")}"
    end

    it 'forbids CSS and XPath selectors in all Gherkin feature files (REQ-03)' do
      feature_files = Dir.glob(File.join(suite_root, 'features/**/*.feature'))
      violations = checker.scan_paths(paths: feature_files, rule_name: :gherkin_no_selectors)

      expect(violations).to be_empty, "Selector leaks in features:\n#{violations.join("\n")}"
    end

    it 'forbids Singletons and global variables across 100% of lib and features (NFR-05)' do
      ruby_files = Dir.glob(File.join(suite_root, '{lib,features}/**/*.rb'))
      violations = checker.scan_paths(paths: ruby_files, rule_name: :no_singletons_or_globals)

      expect(violations).to be_empty, "Singleton/global violations:\n#{violations.join("\n")}"
    end
  end
end

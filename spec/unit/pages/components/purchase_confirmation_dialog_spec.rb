# frozen_string_literal: true

require 'spec_helper'
require 'capybara'
require_relative '../../../../lib/demoblaze/config/suite_config'
require_relative '../../../../lib/demoblaze/pages/components/purchase_confirmation_dialog'

RSpec.describe Demoblaze::Pages::Components::PurchaseConfirmationDialog do
  let(:session_double) { instance_double(Capybara::Session) }
  let(:config) do
    Demoblaze::Config::SuiteConfig.new(
      base_url: 'https://www.demoblaze.com',
      browser: 'chrome',
      headless: true,
      max_wait_time: 8
    )
  end
  let(:sample_lead_text) do
    "Id: 9876543\nAmount: 360 USD\nCard Number: 4111111111111111\nName: Test Customer\nDate: 14/12/2026"
  end

  subject(:dialog) { described_class.new(session: session_double, config: config) }

  describe '#visible_with_title? and #closed?' do
    it 'checks visible confirmation title and closed state' do
      allow(session_double).to receive(:has_css?)
        .with('.sweet-alert.visible', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_css?)
        .with('.sweet-alert.visible h2', exact_text: 'Thank you for your purchase!', visible: true, wait: 8.0)
        .and_return(true)
      allow(session_double).to receive(:has_css?).with('.sweet-alert.visible p.lead', visible: true, wait: 8.0)
                                                 .and_return(true)
      allow(session_double).to receive(:has_no_css?).with('.sweet-alert.visible', visible: true, wait: 8.0)
                                                    .and_return(true)

      expect(dialog.visible_with_title?('Thank you for your purchase!')).to be(true)
      expect(dialog.closed?).to be(true)
    end
  end

  describe '#matches_details?, #valid_id_and_date?, #amount_usd, and #confirm_ok' do
    it 'parses confirmation details, validates id/date, reads amount, and clicks OK' do
      ok_btn = double('OkBtn')
      allow(session_double).to receive(:find)
        .with('.sweet-alert.visible p.lead', visible: true).and_return(double(text: sample_lead_text))
      allow(session_double).to receive(:find)
        .with('.sweet-alert.visible button.confirm', exact_text: 'OK', visible: true).and_return(ok_btn)
      allow(ok_btn).to receive(:click)

      expect(dialog.matches_details?('Name' => 'Test Customer', 'Amount' => '360 USD')).to be(true)
      expect(dialog.valid_id_and_date?).to be(true)
      expect(dialog.amount_usd).to eq(360)

      dialog.confirm_ok
      expect(ok_btn).to have_received(:click)
    end
  end
end

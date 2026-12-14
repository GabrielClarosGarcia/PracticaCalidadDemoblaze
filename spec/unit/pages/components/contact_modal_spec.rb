# frozen_string_literal: true

require 'spec_helper'
require 'capybara'
require_relative '../../../../lib/demoblaze/config/suite_config'
require_relative '../../../../lib/demoblaze/pages/components/contact_modal'

RSpec.describe Demoblaze::Pages::Components::ContactModal do
  let(:session_double) { instance_double(Capybara::Session) }
  let(:config) do
    Demoblaze::Config::SuiteConfig.new(
      base_url: 'https://www.demoblaze.com',
      browser: 'chrome',
      headless: true,
      max_wait_time: 8
    )
  end

  subject(:modal) { described_class.new(session: session_double, config: config) }

  describe '#fields_visible? and #button_visible?' do
    it 'verifies email, name, message fields and Send message button inside #exampleModal' do
      allow(session_double).to receive(:within).with('#exampleModal').and_yield
      allow(session_double).to receive(:has_css?).with('#recipient-email', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_css?).with('#recipient-name', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_css?).with('#message-text', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_button?)
        .with('Send message', exact: true, visible: true, wait: 8.0).and_return(true)

      expect(modal.fields_visible?).to be(true)
      expect(modal.button_visible?('Send message')).to be(true)
    end
  end

  describe '#fill_form and #send_message_expecting_alert (QA-18)' do
    it 'fills form fields and captures confirmation alert deterministically' do
      allow(session_double).to receive(:within).with('#exampleModal').and_yield
      allow(session_double).to receive(:fill_in).with('recipient-email', with: 'qa@example.com')
      allow(session_double).to receive(:fill_in).with('recipient-name', with: 'QA')
      allow(session_double).to receive(:fill_in).with('message-text', with: 'Hello')
      allow(session_double).to receive(:accept_alert).with(wait: 8.0).and_yield.and_return('Thanks for the message!!')
      allow(session_double).to receive(:click_button).with('Send message')

      modal.fill_form(email: 'qa@example.com', name: 'QA', message: 'Hello')

      expect(modal.send_message_expecting_alert).to eq('Thanks for the message!!')
    end
  end

  describe '#close_with and #closed? (QA-18)' do
    it 'waits for settled Bootstrap transition, clicks close control, and verifies closed state' do
      dialog_node = double('DialogNode', style: { 'transform' => 'matrix(1, 0, 0, 1, 0, 0)' })
      close_btn = double('CloseBtn')

      allow(session_double).to receive(:has_css?)
        .with('#exampleModal.show .modal-dialog', visible: true, wait: 8.0) { |&blk| blk.call(dialog_node) }
      allow(session_double).to receive(:find)
        .with('#exampleModal.show .modal-header button.close', visible: true).and_return(close_btn)
      allow(close_btn).to receive(:click)
      allow(session_double).to receive(:has_no_css?).with('#exampleModal.show', visible: true, wait: 8.0)
                                                    .and_return(true)
      allow(session_double).to receive(:has_no_css?).with('.modal-backdrop', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_no_css?).with('body.modal-open', wait: 8.0).and_return(true)

      modal.close_with('header close control')

      expect(close_btn).to have_received(:click)
      expect(modal.closed?).to be(true)
    end

    it 'fails fast when close control is unsupported' do
      expect { modal.close_with('escape') }.to raise_error(ArgumentError, /unsupported contact close control/i)
    end
  end
end

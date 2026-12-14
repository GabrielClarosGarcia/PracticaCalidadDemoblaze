# frozen_string_literal: true

require 'spec_helper'
require 'capybara'
require_relative '../../../../lib/demoblaze/config/suite_config'
require_relative '../../../../lib/demoblaze/pages/components/order_modal'

RSpec.describe Demoblaze::Pages::Components::OrderModal do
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

  describe '#ready? and #closed?' do
    it 'verifies modal readiness and closed state using adaptive Capybara waits' do
      dialog_node = double('DialogNode', style: { 'transform' => 'matrix(1, 0, 0, 1, 0, 0)' })
      allow(session_double).to receive(:has_css?).with('#orderModal.show', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_css?)
        .with('#orderModal.show .modal-dialog', visible: true, wait: 8.0) { |&blk| blk.call(dialog_node) }
      allow(session_double).to receive(:has_css?)
        .with('#orderModal.show #orderModalLabel', exact_text: 'Place order', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_css?).with('#orderModal.show #name', visible: true, wait: 8.0)
                                                 .and_return(true)
      allow(session_double).to receive(:has_no_css?).with('#orderModal.show', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_no_css?).with('.modal-backdrop', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_no_css?).with('body.modal-open', wait: 8.0).and_return(true)

      expect(modal.ready?).to be(true)
      expect(modal.closed?).to be(true)
    end
  end

  describe '#total_displayed?, #total_without_amount?, and #total_amount' do
    it 'validates modal total label with or without numeric amount' do
      allow(session_double).to receive(:has_css?)
        .with('#orderModal.show #totalm', exact_text: 'Total: 360', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_css?)
        .with('#orderModal.show #totalm', exact_text: 'Total:', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:find)
        .with('#orderModal.show #totalm', visible: true).and_return(double(text: 'Total: 360'))

      expect(modal.total_displayed?('Total: 360')).to be(true)
      expect(modal.total_amount).to eq(360)
      allow(session_double).to receive(:find)
        .with('#orderModal.show #totalm', visible: true).and_return(double(text: 'Total:'))
      expect(modal.total_without_amount?('Total:')).to be(true)
    end
  end

  describe '#fill_fields, #field_values, #fields_visible?, and #controls_visible?' do
    it 'fills and reads known fields and fails fast on unknown field names' do
      allow(session_double).to receive(:within).with('#orderModal.show').and_yield
      allow(session_double).to receive(:fill_in).with('name', with: 'Test Customer')
      allow(session_double).to receive(:find).with('#name', visible: true).and_return(double(value: 'Test Customer'))

      modal.fill_fields('Name' => 'Test Customer')

      expect(modal.field_values(['Name'])).to eq('Name' => 'Test Customer')
      expect { modal.fill_fields('Unknown' => 'x') }.to raise_error(ArgumentError, /unknown checkout field/i)
    end

    it 'checks labels, inputs, and controls and fails fast on unknown controls' do
      allow(session_double).to receive(:within).with('#orderModal.show').and_yield
      allow(session_double).to receive(:has_css?)
        .with('label', exact_text: 'Name:', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_css?).with('input#name', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_css?)
        .with('#orderModal.show .modal-footer button', exact_text: 'Purchase', visible: true, wait: 8.0)
        .and_return(true)

      expect(modal.fields_visible?(['Name'])).to be(true)
      expect(modal.controls_visible?(['Purchase'])).to be(true)
      expect { modal.controls_visible?(['Bogus']) }.to raise_error(ArgumentError, /unknown checkout control/i)
    end
  end

  describe '#submit, #submit_expecting_alert, and #close_with (QA-14)' do
    it 'captures mandatory validation alert deterministically via accept_alert' do
      purchase_btn = double('PurchaseBtn')
      allow(session_double).to receive(:within).with('#orderModal.show').and_yield
      allow(session_double).to receive(:fill_in)
      allow(session_double).to receive(:accept_alert)
        .with(wait: 8.0).and_yield.and_return('Please fill out Name and Creditcard.')
      allow(session_double).to receive(:find)
        .with('.modal-footer button', exact_text: 'Purchase', visible: true).and_return(purchase_btn)
      allow(purchase_btn).to receive(:click)

      alert = modal.submit_expecting_alert('Name' => '', 'Credit card' => '')

      expect(alert).to eq('Please fill out Name and Creditcard.')
    end

    it 'closes via header close button and fails fast on unknown close control' do
      close_btn = double('HeaderClose')
      allow(session_double).to receive(:find)
        .with('#orderModal.show .modal-header button.close', visible: true).and_return(close_btn)
      allow(close_btn).to receive(:click)

      modal.close_with('header close button')

      expect(close_btn).to have_received(:click)
      expect { modal.close_with('escape key') }.to raise_error(ArgumentError, /unsupported checkout close control/i)
    end
  end
end

# frozen_string_literal: true

Then('the contact form should display all contact fields') do
  record_action('ContactModal#fields_visible?')
  expect(page_factory.contact_modal.fields_visible?).to be(true)
end

Then('the {string} button should be displayed in the contact form') do |button_text|
  record_action("ContactModal#button_visible?(#{button_text})")
  expect(page_factory.contact_modal.button_visible?(button_text)).to be(true)
end

When('I fill in the contact form with:') do |table|
  values = table.rows_hash
  record_action('ContactModal#fill_form')
  page_factory.contact_modal.fill_form(
    email: values.fetch('Email'),
    name: values.fetch('Name'),
    message: values.fetch('Message')
  )
end

When('I fill in the contact form with email {string}, name {string} and message {string}') do |email, name, message|
  record_action('ContactModal#fill_form')
  page_factory.contact_modal.fill_form(email: email, name: name, message: message)
end

When('I send the contact message') do
  record_action('ContactModal#send_message_expecting_alert')
  @contact_alert = page_factory.contact_modal.send_message_expecting_alert
end

Then('the contact form should display the alert {string}') do |expected_message|
  expect(@contact_alert).to eq(expected_message)
end

When('I close the contact form using the {string}') do |control|
  record_action("ContactModal#close_with(#{control})")
  page_factory.contact_modal.close_with(control)
end

Then('the contact form should be closed') do
  record_action('ContactModal#closed?')
  expect(page_factory.contact_modal.closed?).to be(true)
end

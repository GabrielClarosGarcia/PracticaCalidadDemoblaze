# frozen_string_literal: true

Given('I am viewing the sign-up form') do
  record_action('SignUpModal#open_from')
  page_factory.sign_up_modal.open_from(page_factory.navigation_bar)
  expect(page_factory.navigation_bar.dialog_visible?('Sign up')).to be(true)
end

Then('the sign-up form should display the username and password fields') do
  record_action('SignUpModal#fields_visible?')
  expect(page_factory.sign_up_modal.fields_visible?).to be(true)
end

Then('the sign-up button should be displayed') do
  record_action('SignUpModal#submit_button_visible?')
  expect(page_factory.sign_up_modal.submit_button_visible?).to be(true)
end

When('I submit the sign-up form with username {string} and password {string}') do |username, password|
  record_action('SignUpModal#submit_expecting_alert')
  @signup_username = username.strip.empty? ? '' : test_data_factory.unique_username(prefix: username)
  @signup_password = password
  @signup_alert = page_factory.sign_up_modal.submit_expecting_alert(
    username: @signup_username,
    password: @signup_password
  )
end

Then('the sign-up alert should be {string}') do |expected_alert|
  expect(@signup_alert).to eq(expected_alert)
end

Then('the sign-up form should remain open') do
  record_action('SignUpModal#visible?')
  expect(page_factory.sign_up_modal.visible?).to be(true)
end

Given('a registered account exists with username {string} and password {string}') do |username, password|
  record_action('SignUpModal#register_account')
  page_factory.sign_up_modal.open_from(page_factory.navigation_bar)
  @signup_username = test_data_factory.unique_username(prefix: username)
  @signup_password = password
  @signup_alert = page_factory.sign_up_modal.submit_expecting_alert(
    username: @signup_username,
    password: @signup_password
  )
  expect(@signup_alert).to eq('Sign up successful.')
  page_factory.sign_up_modal.ensure_open_from(page_factory.navigation_bar)
end

When('I submit the same sign-up credentials again') do
  record_action('SignUpModal#submit_duplicate_credentials')
  page_factory.sign_up_modal.ensure_open_from(page_factory.navigation_bar)
  @signup_alert = page_factory.sign_up_modal.submit_expecting_alert(
    username: @signup_username,
    password: @signup_password
  )
end

# frozen_string_literal: true

Given('I am viewing the login form') do
  record_action('LoginModal#open_from')
  page_factory.login_modal.open_from(page_factory.navigation_bar)
  expect(page_factory.navigation_bar.dialog_visible?('Log in')).to be(true)
end

Then('the login form should display the username and password fields') do
  record_action('LoginModal#fields_visible?')
  expect(page_factory.login_modal.fields_visible?).to be(true)
end

Then('the login button should be displayed') do
  record_action('LoginModal#submit_button_visible?')
  expect(page_factory.login_modal.submit_button_visible?).to be(true)
end

When('I submit the login form with username {string} and password {string}') do |username, password|
  record_action('LoginModal#submit_expecting_alert')
  @login_alert = page_factory.login_modal.submit_expecting_alert(username: username, password: password)
end

Then('the login alert should be {string}') do |expected_alert|
  expect(@login_alert).to eq(expected_alert)
end

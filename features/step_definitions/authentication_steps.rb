# frozen_string_literal: true

When('I log in with username {string} and password {string}') do |username, password|
  record_action("LoginModal#log_in(#{username})")
  @authenticated_username = username
  page_factory.login_modal.open_from(page_factory.navigation_bar)
  page_factory.login_modal.log_in(username: username, password: password)
end

Then('I should see my username in the navigation bar') do
  record_action("NavigationBar#logged_in_as?(#{@authenticated_username})")
  expect(page_factory.navigation_bar.logged_in_as?(@authenticated_username)).to be(true)
end

When('I log out') do
  record_action('NavigationBar#click_logout')
  page_factory.navigation_bar.click_logout
end

Then('I should be logged out') do
  record_action('NavigationBar#logged_out?')
  expect(page_factory.navigation_bar.logged_out?).to be(true)
end

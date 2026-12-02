
# frozen_string_literal: true

module LoginHelpers

  LOGIN_MODAL = '#logInModal'

  def submit_login_credentials(username, password)
    page.accept_alert(wait: 10) do
      within(LOGIN_MODAL) do
        fill_in 'loginusername', with: username
        fill_in 'loginpassword', with: password
        click_button 'Log in'
      end
    end
  end

end

World(LoginHelpers)


Given('I am viewing the login form') do
  step 'I select the "Log in" navigation option'
  step 'a dialog titled "Log in" should be displayed'

  unless page.has_css?(
    LoginHelpers::LOGIN_MODAL + '.show',
    visible: true,
    wait: 10
  )
    raise 'The login modal did not open'
  end
end


Then('the login form should display the username and password fields') do
  within(LoginHelpers::LOGIN_MODAL) do
    unless page.has_css?('#loginusername', visible: true)
      raise 'Username field is not displayed'
    end

    unless page.has_css?('#loginpassword', visible: true)
      raise 'Password field is not displayed'
    end
  end

  puts 'Login username and password fields verified'
end


Then('the login button should be displayed') do
  within(LoginHelpers::LOGIN_MODAL) do
    unless page.has_button?(
      'Log in',
      exact: true,
      visible: true
    )
      raise 'Login button is not displayed'
    end
  end

  puts 'Login button verified'
end


When('I submit the login form with username {string} and password {string}') do |username, password|

  @login_username = username

  @login_alert = submit_login_credentials(
    username,
    password
  )

  puts "Username submitted: #{username.empty? ? '(empty)' : username}"
  puts "Login response: #{@login_alert}"
end


When('I submit the login form with the configured username and an incorrect password') do

  username = ENV.fetch('DEMOBLAZE_USERNAME')
  incorrect_password = 'Invalid_QA_Password_2026!'

  @login_alert = submit_login_credentials(
    username,
    incorrect_password
  )

  puts "Username tested: #{username}"
  puts "Login response: #{@login_alert}"
end


When('I log in with the username and password configured for the test account') do
  step 'I log in with a valid account'
end


Then('the login alert should be {string}') do |expected_alert|

  unless @login_alert == expected_alert
    raise(
      "Expected login alert: '#{expected_alert}', " \
      "but received: '#{@login_alert}'"
    )
  end

  puts "Login alert verified: #{@login_alert}"
end

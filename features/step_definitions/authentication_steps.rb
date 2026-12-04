
When('I log in with a valid account') do
  username = ENV.fetch('DEMOBLAZE_USERNAME')

  step %(I log in with username "#{username}" and the configured password)
end

When('I log in with username {string} and the configured password') do |username|
  @username = username
  password = ENV.fetch('DEMOBLAZE_PASSWORD')

  page.current_window.maximize

  find('#login2').click

  within('#logInModal') do
    fill_in 'loginusername', with: @username
    fill_in 'loginpassword', with: password
    click_button 'Log in'
  end

  puts "Login submitted for: #{@username}"
end


Then('I should see my username in the navigation bar') do
  unless page.has_css?('#nameofuser', exact_text: "Welcome #{@username}")
    raise 'The expected username is not displayed'
  end

  unless page.has_css?('#logout2', visible: true)
    raise 'The logout option is not displayed'
  end
end


When('I log out') do
  find('#logout2').click
end

Then('I should be logged out') do
  unless page.has_css?('#login2', visible: true)
    raise 'The login option is not displayed'
  end

  unless page.has_no_css?('#logout2', visible: true)
    raise 'The logout option is still displayed'
  end

  unless page.has_no_css?('#nameofuser', visible: true)
    raise 'The username is still displayed'
  end
end



When('I attempt to sign up with empty credentials') do
  page.current_window.maximize

  find('#signin2').click

  within('#signInModal') do
    fill_in 'sign-username', with: ''
    fill_in 'sign-password', with: ''

    @signup_alert = accept_alert do
      click_button 'Sign up'
    end
  end
end

Then('I should see the alert {string}') do |expected_message|
  unless @signup_alert == expected_message
    raise "Expected '#{expected_message}', but got '#{@signup_alert}'"
  end
end

Then('the signup form should remain open') do
  unless page.has_css?('#signInModal', visible: true)
    raise 'The signup form should remain open'
  end
end
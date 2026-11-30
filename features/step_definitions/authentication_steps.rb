When('I log in with a valid account') do
  @username = ENV.fetch('DEMOBLAZE_USERNAME')
  password = ENV.fetch('DEMOBLAZE_PASSWORD')

  page.current_window.maximize

  find('#login2').click

  within('#logInModal') do
    fill_in 'loginusername', with: @username
    fill_in 'loginpassword', with: password
    click_button 'Log in'
  end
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
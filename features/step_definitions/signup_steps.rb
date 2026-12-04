
# frozen_string_literal: true

require 'securerandom'

module SignupHelpers

  SIGNUP_MODAL = '#signInModal'

  def open_signup_modal
    step 'I select the "Sign up" navigation option'
    step 'a dialog titled "Sign up" should be displayed'

    unless page.has_css?(
      SIGNUP_MODAL + '.show',
      visible: true,
      wait: 10
    )
      raise 'The sign-up modal did not open'
    end
  end

  def ensure_signup_modal_open
    return if page.has_css?(
      SIGNUP_MODAL + '.show',
      visible: true,
      wait: 2
    )

    open_signup_modal
  end

  def submit_signup_form(username, password)
    page.accept_alert(wait: 10) do
      within(SIGNUP_MODAL) do
        fill_in 'sign-username', with: username
        fill_in 'sign-password', with: password
        click_button 'Sign up'
      end
    end
  end

  def generate_signup_username(base_username)
    "#{base_username}_#{SecureRandom.hex(3)}"
  end

end

World(SignupHelpers)


Given('I am viewing the sign-up form') do
  open_signup_modal
end


Then('the sign-up form should display the username and password fields') do
  within(SignupHelpers::SIGNUP_MODAL) do
    unless page.has_css?('#sign-username', visible: true)
      raise 'Username field is not displayed'
    end

    unless page.has_css?('#sign-password', visible: true)
      raise 'Password field is not displayed'
    end
  end

  puts 'Username and password fields verified'
end


Then('the sign-up button should be displayed') do
  within(SignupHelpers::SIGNUP_MODAL) do
    unless page.has_button?(
      'Sign up',
      exact: true,
      visible: true
    )
      raise 'Sign-up button is not displayed'
    end
  end

  puts 'Sign-up button verified'
end


When('I submit the sign-up form with username {string} and password {string}') do |username, password|

  @signup_username = if username.strip.empty?
                       ''
                     else
                       generate_signup_username(username)
                     end

  @signup_password = password

  @signup_alert = submit_signup_form(
    @signup_username,
    @signup_password
  )

  puts "Username submitted: #{@signup_username.empty? ? '(empty)' : @signup_username}"
  puts "Sign-up response: #{@signup_alert}"
end


Then('the sign-up alert should be {string}') do |expected_alert|

  unless @signup_alert == expected_alert
    raise(
      "Expected alert: '#{expected_alert}', " \
      "but received: '#{@signup_alert}'"
    )
  end

  puts "Sign-up alert verified: #{@signup_alert}"
end


Then('the sign-up form should remain open') do
  unless page.has_css?(
    SignupHelpers::SIGNUP_MODAL + '.show',
    visible: true,
    wait: 5
  )
    raise 'The sign-up form should remain open after validation'
  end

  puts 'Sign-up form remains open successfully'
end


Given('a registered account exists with username {string} and password {string}') do |username, password|

  open_signup_modal

  @signup_username = generate_signup_username(username)
  @signup_password = password

  @signup_alert = submit_signup_form(
    @signup_username,
    @signup_password
  )

  unless @signup_alert == 'Sign up successful.'
    raise(
      "Could not create the test account. " \
      "Received: #{@signup_alert}"
    )
  end

  puts "Test account created: #{@signup_username}"

  ensure_signup_modal_open
end


When('I submit the same sign-up credentials again') do

  ensure_signup_modal_open

  @signup_alert = submit_signup_form(
    @signup_username,
    @signup_password
  )

  puts "Duplicate registration response: #{@signup_alert}"
end

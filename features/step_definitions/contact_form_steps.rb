
# frozen_string_literal: true

module ContactModalHelpers

  def close_contact_modal(selector, control_name)
    page.evaluate_script(<<~JS)
      (() => {
        const modal = document.querySelector('#exampleModal');
        const button = modal?.querySelector('#{selector.gsub("#exampleModal ", "")}');

        if (!modal || !button) {
          throw new Error('Contact modal or close control not found');
        }

        window.__contactModalTrace = {
          clickObserved: false,
          hideEvent: false,
          hiddenEvent: false
        };

        button.addEventListener('click', () => {
          window.__contactModalTrace.clickObserved = true;
        }, { once: true, capture: true });

        const jq = window.jQuery;

        if (jq && typeof jq.fn.modal === 'function') {
          jq(modal).one('hide.bs.modal', () => {
            window.__contactModalTrace.hideEvent = true;
          });

          jq(modal).one('hidden.bs.modal', () => {
            window.__contactModalTrace.hiddenEvent = true;
          });
        }
      })();
    JS

    sleep 0.5

    close_button = find(selector, visible: true)

    page.driver.browser.action
      .move_to(close_button.native)
      .click
      .perform

    @contact_modal_control = control_name

    puts "Clicked contact modal control: #{control_name}"
  end

end

World(ContactModalHelpers)

Then('the contact form should display all contact fields') do
  fields = {
    'Contact Email' => '#recipient-email',
    'Contact Name' => '#recipient-name',
    'Message' => '#message-text'
  }

  within('#exampleModal') do
    fields.each do |field_name, selector|
      unless page.has_css?(selector, visible: true)
        raise "The field '#{field_name}' is not displayed"
      end

      puts "Contact field verified: #{field_name}"
    end
  end
end

Then('the {string} button should be displayed in the contact form') do |button_text|
  within('#exampleModal') do
    unless page.has_button?(
      button_text,
      exact: true,
      visible: true
    )
      raise "The button '#{button_text}' is not displayed"
    end
  end

  puts "Contact button verified: #{button_text}"
end

When('I fill in the contact form with:') do |table|
  values = table.rows_hash

  within('#exampleModal') do
    fill_in 'recipient-email', with: values.fetch('Email')
    fill_in 'recipient-name', with: values.fetch('Name')
    fill_in 'message-text', with: values.fetch('Message')
  end
end

When('I fill in the contact form with email {string}, name {string} and message {string}') do |email, name, message|
  within('#exampleModal') do
    fill_in 'recipient-email', with: email
    fill_in 'recipient-name', with: name
    fill_in 'message-text', with: message
  end
end

When('I send the contact message') do
  within('#exampleModal') do
    click_button 'Send message'
  end
end

Then('the contact form should display the alert {string}') do |expected_message|
  alert = page.driver.browser.switch_to.alert
  actual_message = alert.text

  alert.accept

  unless actual_message == expected_message
    raise "Expected alert '#{expected_message}', " \
          "but received '#{actual_message}'"
  end

  puts "Contact alert verified: #{actual_message}"
end

When('I close the contact form using the header control') do
  close_contact_modal(
    '#exampleModal .modal-header button.close',
    'Header X'
  )
end

When('I close the contact form using the footer control') do
  close_contact_modal(
    '#exampleModal .modal-footer button[data-dismiss="modal"]',
    'Footer Close'
  )
end

Then('the contact form should be closed') do
  modal_closed = page.has_no_css?(
    '#exampleModal.show',
    visible: true,
    wait: 10
  )

  backdrop_closed = page.has_no_css?(
    '.modal-backdrop',
    visible: true,
    wait: 10
  )

  body_restored = page.has_no_css?(
    'body.modal-open',
    visible: true,
    wait: 10
  )

  diagnostics = page.evaluate_script(<<~JS)
    (() => {
      const modal = document.querySelector('#exampleModal');

      return {
        trace: window.__contactModalTrace,
        classes: modal?.className,
        display: modal ? getComputedStyle(modal).display : null,
        bodyClasses: document.body.className,
        backdropCount: document.querySelectorAll(
          '.modal-backdrop'
        ).length
      };
    })()
  JS

  trace = diagnostics['trace'] || {}

  checks = {
    'Modal hidden' => modal_closed,
    'Backdrop removed' => backdrop_closed,
    'Body restored' => body_restored,
    'Control clicked' => trace['clickObserved'],
    'Bootstrap hide event' => trace['hideEvent'],
    'Bootstrap hidden event' => trace['hiddenEvent']
  }

  puts "\n===== CONTACT MODAL VALIDATION ====="
  puts "Control: #{@contact_modal_control}"
  puts diagnostics.inspect

  failed_checks = checks.select { |_name, result| result != true }

  unless failed_checks.empty?
    raise(
      "Contact modal did not close correctly. " \
      "Failed checks: #{failed_checks.inspect}"
    )
  end

  puts 'Contact form closed successfully'
  puts 'All modal closure validations passed'
end

# frozen_string_literal: true

module ApplicationHelper
  def form_error_notification(object)
    return unless object&.errors&.any?

    tag.div class: "error-message text-danger fw-bold" do
      sanitize(object.errors.full_messages.to_sentence)
    end
  end
end

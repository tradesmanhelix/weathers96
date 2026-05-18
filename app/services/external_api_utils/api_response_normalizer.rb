# frozen_string_literal: true

class ExternalApiUtils::ApiResponseNormalizer
  def normalize_api_response(response:)
    return {} if response.blank?

    response_body = response.body
    normalized = response_body

    if response_body.is_a?(Array)
      resp_arr = []

      response_body.each do |el|
        el = el.with_indifferent_access if el.is_a?(Hash)

        resp_arr.push(el)
      end

      normalized = resp_arr
    elsif response_body.is_a?(Hash)
      normalized = response_body.with_indifferent_access
    end

    return normalized
  end
end

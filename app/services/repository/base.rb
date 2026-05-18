# frozen_string_literal: true

class Repository::Base
  private

  def clear_cache_for_keys(cache_keys)
    cache_keys.each do |cache_key|
      Rails.cache.delete(cache_key)
    end
  end
end


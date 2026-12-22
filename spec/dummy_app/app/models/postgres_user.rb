# frozen_string_literal: true

class PostgresUser < ApplicationRecord
  has_paper_trail
  normalizes :tags, with: ->(tags) { tags.compact_blank }
end

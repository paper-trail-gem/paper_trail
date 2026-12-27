# frozen_string_literal: true

# This model tests ActiveRecord::Enum.
class PostWithStatus < ApplicationRecord
  has_paper_trail

  enum :status, { draft: 0, published: 1, archived: 2 }
end

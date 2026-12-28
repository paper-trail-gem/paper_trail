# frozen_string_literal: true

# See also `Vegetable` which uses `JsonbVersion`.
class Fruit < ApplicationRecord
  if %w[mysql postgres].include?(ENV["DB"])
    has_paper_trail versions: { class_name: "JsonVersion" }
  end

  encrypts :supplier
end

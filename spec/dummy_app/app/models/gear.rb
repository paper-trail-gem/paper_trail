# frozen_string_literal: true

# Uses a custom version class whose table has no `item_type` column.
class Gear < ApplicationRecord
  has_paper_trail versions: { class_name: "GearVersion" }, item_type: false
end

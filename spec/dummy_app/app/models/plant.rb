# frozen_string_literal: true

class Plant < ApplicationRecord
  has_paper_trail
  self.inheritance_column = "species"

  class << self
    # Rails 6.1 adds a public method to overwrite sti finder methods.
    #
    # See https://github.com/rails/rails/pull/37500
    def sti_class_for(type_name)
      super(type_name.camelize)
    end
  end
end

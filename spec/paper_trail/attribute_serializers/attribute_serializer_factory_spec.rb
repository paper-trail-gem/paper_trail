# frozen_string_literal: true

require "spec_helper"

module PaperTrail
  module AttributeSerializers
    ::RSpec.describe AttributeSerializerFactory do
      if ENV["DB"] == "postgres"
        describe ".for" do
          it "returns a postgres array serializer for an array column" do
            expect(described_class.for(PostgresUser, "post_ids")).to be_a(
              TypeSerializers::PostgresArraySerializer
            )
          end

          it "returns a postgres array serializer for an array column that uses normalizes" do
            expect(described_class.for(PostgresUser, "tags")).to be_a(
              TypeSerializers::PostgresArraySerializer
            )
          end
        end
      end
    end
  end
end

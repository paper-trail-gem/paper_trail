# frozen_string_literal: true

require "spec_helper"

# The `postgres_users` table tests postgres' array data type. So, that table is
# only created when testing against postgres.
if ENV["DB"] == "postgres"
  RSpec.describe PostgresUser, :versioning do
    it "records changes to a normalized array column as plain arrays" do
      user = described_class.create!(tags: %w[a])
      user.update!(tags: ["a", "", "b"])

      expect(user.versions.last.changeset["tags"]).to eq([%w[a], %w[a b]])
    end

    it "reifies a normalized array column" do
      user = described_class.create!(tags: %w[a])
      user.update!(tags: %w[a b])

      expect(user.versions.last.reify.tags).to eq(%w[a])
    end
  end
end

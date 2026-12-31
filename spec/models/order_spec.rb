# frozen_string_literal: true

require "spec_helper"

RSpec.describe Order, :versioning do
  context "when the record destroyed" do
    it "creates a version record for association" do
      customer = Customer.create!
      described_class.create!(customer: customer)
      described_class.destroy_all

      expect(customer.versions.count).to(eq(3))
    end
  end

  context "when the customer is updated, then touched by the order" do
    it "records the changes of the customer once" do
      customer = Customer.create!(name: "Alice")
      Customer.transaction do
        customer.update!(name: "Bob")
        described_class.create!(customer: customer)
      end

      changes = customer.versions.where(event: "update").map(&:changeset)
      expect(changes).to eq([{ "name" => %w[Alice Bob] }, {}])
    end
  end
end

# frozen_string_literal: true

require "spec_helper"
require_dependency "on/create"

module On
  RSpec.describe Touch, :versioning do
    describe "#create" do
      it "does not create a version" do
        record = described_class.create(name: "Alice")
        expect(record.versions.count).to eq(0)
      end
    end

    describe "#touch" do
      it "creates a version" do
        record = described_class.create(name: "Alice")
        expect { record.touch }.to(
          change { record.versions.count }.by(+1)
        )
        expect(record.versions.last.event).to eq("update")
      end

      it "saves a object" do
        record = described_class.create(name: "Alice")
        record.touch
        expect(record.versions.last.reify.name).to eq("Alice")
      end

      it "saves object_changes" do
        record = described_class.create(name: "Alice")
        record.touch
        expect(record.versions.last.changeset.keys).to eq(["updated_at"])
      end
    end

    describe "#touch_later" do
      it "does not save the changes of the previous save in object_changes" do
        record = described_class.create(name: "Alice")
        described_class.transaction do
          record.update!(name: "Bob")
          record.touch_later
        end
        expect(record.versions.count).to eq(1)
        expect(record.versions.last.object_changes).to be_nil
      end
    end

    describe "#update" do
      it "does not create a version" do
        record = described_class.create(name: "Alice")
        record.update(name: "Andrew")
        expect(record.versions.count).to eq(0)
      end
    end
  end
end

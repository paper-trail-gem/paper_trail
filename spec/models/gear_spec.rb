# frozen_string_literal: true

require "spec_helper"

# `Gear` uses `has_paper_trail item_type: false`, so `gear_versions` has no
# `item_type` column.
RSpec.describe Gear, :versioning do
  it "records create, update and destroy versions without an item_type column" do
    gear = described_class.create!(name: "Spur")
    gear.update!(name: "Helical")
    gear.destroy!
    expect(GearVersion.column_names).not_to include("item_type")
    expect(GearVersion.where(item_id: gear.id).pluck(:event)).to eq(%w[create update destroy])
    expect(PaperTrail::Version.count).to eq(0)
  end

  it "reads versions through the has_many and the item through the belongs_to" do
    gear = described_class.create!(name: "Spur")
    gear.update!(name: "Helical")
    expect(gear.versions.map(&:event)).to eq(%w[create update])
    expect(gear.versions.last.item).to eq(gear)
  end

  it "reifies the previous state" do
    gear = described_class.create!(name: "Spur")
    gear.update!(name: "Helical")
    expect(gear.versions.last.reify.name).to eq("Spur")
  end

  it "reifies a destroyed item" do
    gear = described_class.create!(name: "Spur")
    gear.destroy!
    reified = GearVersion.where(item_id: gear.id).last.reify
    expect(reified).to be_a(described_class)
    expect(reified.name).to eq("Spur")
  end

  it "reifies a destroyed single table inheritance subclass as the subclass" do
    cog = Cog.create!(name: "Pinion")
    cog.destroy!
    expect(GearVersion.where(item_id: cog.id).last.reify).to be_a(Cog)
  end

  it "finds the previous and next versions of the same item only" do
    gear = described_class.create!(name: "Spur")
    other = described_class.create!(name: "Worm")
    gear.update!(name: "Helical")
    other.update!(name: "Bevel")
    first, second = gear.versions.to_a
    expect(first.next).to eq(second)
    expect(second.previous).to eq(first)
    expect(second.index).to eq(1)
  end

  it "records the changeset" do
    gear = described_class.create!(name: "Spur")
    gear.update!(name: "Helical")
    expect(gear.versions.last.changeset).to include("name" => %w[Spur Helical])
  end

  it "raises when item_type: false is used with the default version class" do
    stub_const("Sprocket", Class.new(ApplicationRecord) { self.table_name = "gears" })
    expect {
      Sprocket.has_paper_trail(item_type: false)
    }.to raise_error(PaperTrail::Error, /needs a custom version class/)
  end

  it "raises when another model uses a version class set up with item_type: false" do
    stub_const("Sprocket", Class.new(ApplicationRecord) { self.table_name = "gears" })
    expect {
      Sprocket.has_paper_trail(versions: { class_name: "GearVersion" }, item_type: false)
    }.to raise_error(PaperTrail::Error, /Gear already uses it/)
  end

  it "raises when a model with item_type uses a version class set up with item_type: false" do
    stub_const("Sprocket", Class.new(ApplicationRecord) { self.table_name = "gears" })
    expect {
      Sprocket.has_paper_trail(versions: { class_name: "GearVersion" })
    }.to raise_error(PaperTrail::Error, /Gear already uses it/)
  end
end

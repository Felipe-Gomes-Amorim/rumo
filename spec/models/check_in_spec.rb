require "rails_helper"

RSpec.describe CheckIn, type: :model do
  let(:key_result) { create(:key_result, start_value: 0, target_value: 100) }

  it "is valid with the factory defaults" do
    expect(build(:check_in)).to be_valid
  end

  it "requires a value and a date" do
    check_in = build(:check_in, value: nil, checked_on: nil)

    expect(check_in).not_to be_valid
    expect(check_in.errors[:value]).to be_present
    expect(check_in.errors[:checked_on]).to be_present
  end

  it "does not accept a date in the future" do
    check_in = build(:check_in, checked_on: Date.current.tomorrow)

    expect(check_in).not_to be_valid
    expect(check_in.errors[:checked_on]).to include("não pode estar no futuro")
  end

  it "does not need a comment" do
    expect(build(:check_in, comment: "")).to be_valid
  end

  describe "updating the key result" do
    it "sets the key result's current value" do
      create(:check_in, key_result: key_result, value: 40)

      expect(key_result.reload.current_value).to eq(40)
      expect(key_result.progress).to eq(40)
    end

    it "follows the most recent check-in by date" do
      create(:check_in, key_result: key_result, value: 40, checked_on: Date.current - 7)
      create(:check_in, key_result: key_result, value: 60, checked_on: Date.current)

      expect(key_result.reload.current_value).to eq(60)
    end

    it "keeps the newer value when an older check-in is added late" do
      create(:check_in, key_result: key_result, value: 60, checked_on: Date.current)
      create(:check_in, key_result: key_result, value: 40, checked_on: Date.current - 7)

      expect(key_result.reload.current_value).to eq(60)
    end

    it "saves nothing when the key result cannot be updated (same transaction)" do
      # Corrupt the key result directly in the database, so its update! fails validation.
      key_result.update_column(:title, "")

      expect { create(:check_in, key_result: key_result, value: 40) }
        .to raise_error(ActiveRecord::RecordInvalid)
      expect(CheckIn.count).to eq(0)
      expect(key_result.reload.current_value).to eq(0)
    end
  end

  describe "associations" do
    it "lists the key result's check-ins newest first" do
      older = create(:check_in, key_result: key_result, checked_on: Date.current - 3)
      newer = create(:check_in, key_result: key_result, checked_on: Date.current)

      expect(key_result.check_ins).to eq([ newer, older ])
    end

    it "goes away with its key result" do
      check_in = create(:check_in)

      expect { check_in.key_result.destroy }.to change(CheckIn, :count).by(-1)
    end

    it "keeps a user who made check-ins from being destroyed" do
      check_in = create(:check_in)

      expect(check_in.user.destroy).to be(false)
    end
  end
end

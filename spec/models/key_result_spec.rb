require "rails_helper"

RSpec.describe KeyResult, type: :model do
  it "is valid with the factory defaults" do
    expect(build(:key_result)).to be_valid
  end

  it "requires a title, a start value and a target value" do
    key_result = build(:key_result, title: "", start_value: nil, target_value: nil)

    expect(key_result).not_to be_valid
    expect(key_result.errors[:title]).to be_present
    expect(key_result.errors[:start_value]).to be_present
    expect(key_result.errors[:target_value]).to be_present
  end

  it "rejects a target equal to the start value" do
    key_result = build(:key_result, start_value: 10, target_value: 10)

    expect(key_result).not_to be_valid
    expect(key_result.errors[:target_value]).to include("deve ser diferente do valor inicial")
  end

  it "starts with the current value equal to the start value" do
    key_result = create(:key_result, start_value: 20, target_value: 80)

    expect(key_result.current_value).to eq(20)
  end

  it "keeps an explicit current value" do
    key_result = create(:key_result, start_value: 20, target_value: 80, current_value: 50)

    expect(key_result.current_value).to eq(50)
  end

  it "stores values exactly (decimal, not float)" do
    key_result = create(:key_result, start_value: "0.1", target_value: "0.3", current_value: "0.2")

    expect(key_result.reload.current_value - key_result.start_value).to eq(BigDecimal("0.1"))
  end

  describe "#progress" do
    def progress(start:, target:, current:)
      build(:key_result, start_value: start, target_value: target, current_value: current).progress
    end

    it "is 0 at the start value" do
      expect(progress(start: 0, target: 100, current: 0)).to eq(0)
    end

    it "is the share of the way from start to target" do
      expect(progress(start: 0, target: 200, current: 50)).to eq(25)
    end

    it "is measured from the start value, not from zero" do
      expect(progress(start: 100, target: 200, current: 150)).to eq(50)
    end

    it "is 100 at the target" do
      expect(progress(start: 0, target: 100, current: 100)).to eq(100)
    end

    it "is capped at 100 when the target is exceeded" do
      expect(progress(start: 0, target: 100, current: 130)).to eq(100)
    end

    it "is never negative when the value moves the wrong way" do
      expect(progress(start: 50, target: 100, current: 20)).to eq(0)
    end

    it "works for targets that decrease (e.g. reduce churn from 10% to 5%)" do
      expect(progress(start: 10, target: 5, current: 7.5)).to eq(50)
    end

    it "rounds to a whole percentage" do
      expect(progress(start: 0, target: 3, current: 1)).to eq(33)
    end
  end

  describe "objective progress" do
    it "is the average of its key results" do
      objective = create(:objective)
      create(:key_result, objective: objective, start_value: 0, target_value: 100, current_value: 100)
      create(:key_result, objective: objective, start_value: 0, target_value: 100, current_value: 50)

      expect(objective.progress).to eq(75)
    end

    it "is 0 when the objective has no key results" do
      expect(create(:objective).progress).to eq(0)
    end
  end

  it "is destroyed together with its objective" do
    key_result = create(:key_result)

    expect { key_result.objective.destroy }.to change(KeyResult, :count).by(-1)
  end
end

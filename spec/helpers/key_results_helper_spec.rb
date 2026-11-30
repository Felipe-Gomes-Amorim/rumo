require "rails_helper"

RSpec.describe KeyResultsHelper, type: :helper do
  describe "#key_result_number" do
    it "drops useless zeros" do
      expect(helper.key_result_number(BigDecimal("200.00"))).to eq("200")
    end

    it "uses Brazilian separators" do
      expect(helper.key_result_number(BigDecimal("1500.50"))).to eq("1.500,5")
    end
  end

  describe "#key_result_values" do
    it "shows current and target with the unit" do
      key_result = build(:key_result, current_value: 200, target_value: 300, unit: "clientes")

      expect(helper.key_result_values(key_result)).to eq("200 clientes (meta: 300 clientes)")
    end

    it "reads well for decreasing targets too" do
      key_result = build(:key_result, start_value: 4, current_value: 2.5, target_value: 1, unit: "segundos")

      expect(helper.key_result_values(key_result)).to eq("2,5 segundos (meta: 1 segundos)")
    end

    it "works without a unit" do
      key_result = build(:key_result, current_value: 1, target_value: 5, unit: "")

      expect(helper.key_result_values(key_result)).to eq("1 (meta: 5)")
    end
  end
end

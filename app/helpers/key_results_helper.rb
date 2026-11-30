module KeyResultsHelper
  # 200.0 → "200", 1500.5 → "1.500,5". The "." and "," separators come from the pt-BR
  # locale (rails-i18n); strip_insignificant_zeros drops the useless ",00".
  def key_result_number(value)
    number_with_precision(value, precision: 2, strip_insignificant_zeros: true)
  end

  # "200 clientes (meta: 300 clientes)". Reads well whether the target goes up or down
  # (e.g. "2,5 segundos (meta: 1 segundos)").
  def key_result_values(key_result)
    current = with_unit(key_result.current_value, key_result.unit)
    target = with_unit(key_result.target_value, key_result.unit)
    "#{current} (meta: #{target})"
  end

  private
    def with_unit(value, unit)
      [ key_result_number(value), unit ].compact_blank.join(" ")
    end
end

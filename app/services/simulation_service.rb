class SimulationService
  class << self
    def single_margin(document, question)
      model = extract_model(question)
      return error("Model not specified.") unless model

      margin = extract_margins(question).first
      return error("Margin not specified.") unless margin

      row = find_row(document, model)
      return error("Model not found.") unless row
      binding.pry
      base, region, volume = extract_values(row)
      result = PricingEngine.calculate(
        base_cost: base,
        region_adj: region,
        volume_disc: volume,
        margin: margin
      )

      {
        answer: "For #{model}, with #{margin}% margin, final price is #{result[:final_price]}."
      }
    end


    def margin_difference(document, question)
      model = extract_model(question)
      return error("Model not specified.") unless model

      margins = extract_margins(question)
      return error("Two margins required.") unless margins.size >= 2
      row = find_row(document, model)
      return error("Model not found.") unless row

      base, region, volume = extract_values(row)
      binding.pry
      result1 = PricingEngine.calculate(
        base_cost: base,
        region_adj: region,
        volume_disc: volume,
        margin: margins[0]
      )

      result2 = PricingEngine.calculate(
        base_cost: base,
        region_adj: region,
        volume_disc: volume,
        margin: margins[1]
      )

      difference = (result2[:final_price] - result1[:final_price]).round(2)

      percentage_impact = ((difference / result1[:final_price]) * 100).round(2)

      {
        model: model,
        margin_1: margins[0],
        price_1: result1[:final_price],
        margin_2: margins[1],
        price_2: result2[:final_price],
        difference: difference,
        percentage_impact: percentage_impact
      }
    end


  def break_even(document, question)
    model = extract_model(question)
    return error("Model not specified.") unless model

    target = question.scan(/\d+/).last.to_f
    return error("Target price missing.") if target.zero?

    row = find_row(document, model)
    return error("Model not found.") unless row
    binding.pry
    base, region, volume = extract_values(row)
    discounted = base + region - volume

    required_margin = PricingEngine.break_even(
      discounted_cost: discounted,
      target_price: target
    )

    {
      answer: "To reach #{target}, #{model} requires a margin of #{required_margin}%."
    }
  end


    private

    def extract_model(question)
      AVAILABLE_MODELS.find { |m| question.downcase.include?(m.downcase) }
    end

    def extract_margins(question)
      question.scan(/(\d+)%/).flatten.map(&:to_f)
    end

    def find_row(document, model)
      ExtractedRow
        .joins(:extracted_table)
        .where(extracted_tables: { document_id: document.id })
        .where("raw_data::text ILIKE ?", "%#{model}%")
        .first
    end

      AVAILABLE_MODELS = [
        "HVAC-X100",
        "HVAC-X200", 
        "HVAC-X300", 
        "HVAC-Z500",
        "Daikin FTKM35",
        "Voltas 183V",
        "BlueStar IC318",
        "LG RS-Q19",
        "Carrier Ester CXI"
      ]

      def extract_values(row)
        values = row.raw_data["row"].split(/\s+/).reject(&:blank?)
          # Detect Old HVAC format (starts with HVAC-)
          if values.first.match?(/^HVAC-/i)
           extracted_val = {
              format: :enterprise,
              model: values[0],
              base_cost: values[1].to_f,
              region_adj: values[2].to_f,
              volume_discount: values[3].to_f,
              margin: values[4].to_f
            }

          else
            # Indian format (brand + model before numbers)

            # Find first numeric column
              first_number_index = values.index { |v| v.match?(/^\d+(\.\d+)?$/) }

              model_name = values[0...first_number_index].join(" ")
              binding.pry
              extracted_val = {
                format: :indian,
                model: model_name,
                base_cost: values[first_number_index].to_f,
                region_adj: values[first_number_index + 1].to_f,
                volume_discount: values[first_number_index + 2].to_f,
                margin: values[first_number_index + 3].delete("%").to_f,
                extra: values[-2..-1].join(" ")
              }
          end
        [extracted_val[:base_cost], extracted_val[:region_adj], extracted_val[:volume_discount]]
      end

    def error(msg)
      { answer: msg }
    end
  end
end

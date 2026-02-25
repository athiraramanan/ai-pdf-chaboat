# class PricingEngine
#   def self.calculate(params)
#     base = params[:base_cost].to_f
#     region = params[:region_adj].to_f
#     volume = params[:volume_disc].to_f
#     margin = params[:margin].to_f
#     # byebug
#     p "#{params} paramsparamsparamsparams"
#     adjusted = base + region
#     discounted = adjusted - volume
#     final = discounted * (1 + margin / 100.0)

#     {
#       adjusted_cost: adjusted.round(2),
#       discounted_cost: discounted.round(2),
#       final_price: final.round(2)
#     }
#   end
# end


class PricingEngine
  def self.calculate(base_cost:, region_adj:, volume_disc:, margin:)
    adjusted = base_cost.to_f + region_adj.to_f
    discounted = adjusted - volume_disc.to_f
    final = discounted * (1 + margin.to_f / 100.0)
    binding.pry
    {
      adjusted_cost: adjusted.round(2),
      discounted_cost: discounted.round(2),
      final_price: final.round(2)
    }
  end

  def self.break_even(discounted_cost:, target_price:)
    binding.pry
    (((target_price / discounted_cost) - 1) * 100).round(2)
  end
end

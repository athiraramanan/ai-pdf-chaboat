class PricingEngine
  def self.calculate(params)
    base = params[:base_cost].to_f
    region = params[:region_adj].to_f
    volume = params[:volume_disc].to_f
    margin = params[:margin].to_f
    # byebug
    p "#{params} paramsparamsparamsparams"
    adjusted = base + region
    discounted = adjusted - volume
    final = discounted * (1 + margin / 100.0)

    {
      adjusted_cost: adjusted.round(2),
      discounted_cost: discounted.round(2),
      final_price: final.round(2)
    }
  end
end

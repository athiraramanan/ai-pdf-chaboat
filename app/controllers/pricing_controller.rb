class PricingController < ApplicationController
  def calculate
    result = PricingEngine.calculate(
      base_cost: params[:base_cost],
      region_adj: params[:region_adj],
      volume_disc: params[:volume_disc],
      margin: params[:margin]
    )

    render json: result
  end

  def break_even
    result = PricingEngine.break_even(
      discounted_cost: params[:discounted_cost].to_f,
      target_price: params[:target_price].to_f
    )

    render json: { required_margin: result }
  end
end

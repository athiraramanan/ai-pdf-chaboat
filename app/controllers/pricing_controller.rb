class PricingController < ApplicationController
  def calculate
    result = PricingEngine.calculate(params)
    render json: result
  end
end

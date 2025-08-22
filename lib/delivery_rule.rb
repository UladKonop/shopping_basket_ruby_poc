# frozen_string_literal: true

# Represents a delivery charge rule
class DeliveryRule
  attr_reader :threshold, :charge

  def initialize(threshold:, charge:)
    @threshold = threshold
    @charge = charge
  end
end

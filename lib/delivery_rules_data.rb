# frozen_string_literal: true

# Delivery charge rules setup
require_relative 'delivery_rule'

DELIVERY_RULES = [
  DeliveryRule.new(threshold: 0, charge: 4.95),
  DeliveryRule.new(threshold: 50, charge: 2.95),
  DeliveryRule.new(threshold: 90, charge: 0.0)
].freeze

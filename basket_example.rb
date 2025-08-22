# frozen_string_literal: true

# Simple usage example of the shopping basket
require_relative 'lib/basket'
require_relative 'lib/catalogue_data'
require_relative 'lib/delivery_rules_data'
require_relative 'lib/offers_data'

# Create a basket with catalogue, delivery rules and offers
basket = Basket.new(
  catalogue: CATALOGUE,
  delivery_rules: DELIVERY_RULES,
  offers: OFFERS
)

# Add some products
basket.add('R01')  # Red Widget
basket.add('G01')  # Green Widget

# Calculate and display total
puts 'Products: R01, G01'
puts format('Total: $%.2f', basket.total)

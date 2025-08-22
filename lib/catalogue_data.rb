# frozen_string_literal: true

# Product catalogue setup
require_relative 'product'
require_relative 'catalogue'

# Create individual products
RED_WIDGET = Product.new(code: 'R01', name: 'Red Widget', price: 32.95)
GREEN_WIDGET = Product.new(code: 'G01', name: 'Green Widget', price: 24.95)
BLUE_WIDGET = Product.new(code: 'B01', name: 'Blue Widget', price: 7.95)

# For backward compatibility
CATALOGUE = [RED_WIDGET, GREEN_WIDGET, BLUE_WIDGET].freeze

# Enhanced catalogue with faster lookups
ENHANCED_CATALOGUE = Catalogue.new(CATALOGUE)

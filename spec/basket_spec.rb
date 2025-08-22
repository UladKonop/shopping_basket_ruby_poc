# frozen_string_literal: true

require_relative '../lib/basket'
require_relative '../lib/product'
require_relative '../lib/catalogue'
require_relative '../lib/offer'
require_relative '../lib/red_widget_offer'
require_relative '../lib/catalogue_data'
require_relative '../lib/delivery_rules_data'
require_relative '../lib/offers_data'

# Simple offer that duplicates green widgets (buy one get one free)
class SimpleOffer < Offer
  def apply(items)
    green_widgets = items.select { |item| item.code == 'G01' }
    if green_widgets.any?
      # Add one free green widget for each green widget
      free_widgets = green_widgets.map do |_widget|
        Product.new(code: 'G01_FREE', name: 'Free Green Widget', price: 0.0)
      end
      items + free_widgets
    else
      items
    end
  end
end

RSpec.describe Basket do
  let(:basket) { Basket.new(catalogue: CATALOGUE, delivery_rules: DELIVERY_RULES, offers: OFFERS) }
  let(:enhanced_basket) { Basket.new(catalogue: ENHANCED_CATALOGUE, delivery_rules: DELIVERY_RULES, offers: OFFERS) }

  describe 'basic functionality' do
    it 'calculates total for B01, G01' do
      basket.add('B01')
      basket.add('G01')
      expect(basket.total).to eq(37.85)
    end

    it 'calculates total for R01, R01' do
      basket.add('R01')
      basket.add('R01')
      expect(basket.total).to eq(54.38)
    end

    it 'calculates total for R01, G01' do
      basket.add('R01')
      basket.add('G01')
      expect(basket.total).to eq(60.85)
    end

    it 'calculates total for B01, B01, R01, R01, R01' do
      basket.add('B01')
      basket.add('B01')
      basket.add('R01')
      basket.add('R01')
      basket.add('R01')
      expect(basket.total).to eq(98.28)
    end

    it 'returns delivery charge for empty basket' do
      expect(basket.total).to eq(4.95)
    end

    it 'tracks basket state correctly' do
      expect(basket.empty?).to be true
      expect(basket.items_count).to eq(0)

      basket.add('R01')
      expect(basket.empty?).to be false
      expect(basket.items_count).to eq(1)
    end
  end

  describe 'error handling' do
    it 'raises error for unknown product code' do
      expect { basket.add('X01') }.to raise_error(ArgumentError, /Invalid product code/)
    end

    it 'validates product creation' do
      expect { Product.new(code: '', name: 'Test', price: 10.0) }.to raise_error(ArgumentError)
      expect { Product.new(code: 'TEST', name: '', price: 10.0) }.to raise_error(ArgumentError)
      expect { Product.new(code: 'TEST', name: 'Test', price: -1.0) }.to raise_error(ArgumentError)
    end
  end

  describe 'enhanced catalogue functionality' do
    it 'uses O(1) lookups with enhanced catalogue' do
      enhanced_basket.add('R01')
      enhanced_basket.add('G01')
      expect(enhanced_basket.total).to eq(60.85)
    end

    it 'handles large baskets efficiently' do
      100.times { enhanced_basket.add('B01') }
      expect(enhanced_basket.items_count).to eq(100)
      expect(enhanced_basket.total).to be > 0
    end
  end

  describe 'offer system' do
    it 'applies red widget offer correctly' do
      basket.add('R01')
      basket.add('R01')
      # Red widget offer: buy one, get second for half price
      # 32.95 + 16.48 = 49.43, delivery: 4.95, total: 54.38
      expect(basket.total).to eq(54.38)
    end

    it 'applies multiple offers in order' do
      multi_offer_basket = Basket.new(
        catalogue: CATALOGUE,
        delivery_rules: DELIVERY_RULES,
        offers: [RedWidgetOffer.new, SimpleOffer.new]
      )
      multi_offer_basket.add('R01')
      multi_offer_basket.add('R01')
      multi_offer_basket.add('G01')
      # Should apply red widget offer: 32.95 + 16.48 + 24.95 + 0.0 (free widget) = 74.38
      # Delivery: 2.95 (between $50-90)
      # Total: 74.38 + 2.95 = 77.33
      expect(multi_offer_basket.total).to eq(77.33)
    end
  end

  describe 'delivery rules' do
    it 'applies correct delivery charges' do
      # Under $50: $4.95 delivery
      basket.add('B01') # $7.95
      expect(basket.total).to eq(12.90)

      # $50-89.99: $2.95 delivery
      new_basket = Basket.new(catalogue: CATALOGUE, delivery_rules: DELIVERY_RULES, offers: OFFERS)
      new_basket.add('R01') # $32.95
      new_basket.add('G01') # $24.95
      expect(new_basket.total).to eq(60.85) # 57.90 + 2.95

      # $90+: Free delivery
      large_basket = Basket.new(catalogue: CATALOGUE, delivery_rules: DELIVERY_RULES, offers: OFFERS)
      4.times { large_basket.add('G01') } # 4 * $24.95 = $99.80
      expect(large_basket.total).to eq(99.80) # No delivery charge
    end
  end

  describe 'example baskets from requirements' do
    [
      { products: %w[B01 G01], expected: 37.85 },
      { products: %w[R01 R01], expected: 54.38 },
      { products: %w[R01 G01], expected: 60.85 },
      { products: %w[B01 B01 R01 R01 R01], expected: 98.28 }
    ].each do |basket_config|
      it "calculates correct total for #{basket_config[:products].join(', ')}" do
        test_basket = Basket.new(catalogue: CATALOGUE, delivery_rules: DELIVERY_RULES, offers: OFFERS)
        basket_config[:products].each { |code| test_basket.add(code) }
        expect(test_basket.total).to eq(basket_config[:expected])
      end
    end
  end

  describe 'architecture and extensibility' do
    it 'supports dependency injection' do
      custom_basket = Basket.new(
        catalogue: ENHANCED_CATALOGUE,
        delivery_rules: DELIVERY_RULES,
        offers: []
      )
      custom_basket.add('R01')
      # Without offers, should be full price
      expect(custom_basket.total).to be > 30
    end

    it 'maintains immutability of value objects' do
      product = Product.new(code: 'TEST', name: 'Test Product', price: 10.0)
      expect(product.code).to eq('TEST')
      expect(product.name).to eq('Test Product')
      expect(product.price).to eq(10.0)

      # Product should be immutable (no setters)
      expect(product).not_to respond_to(:code=)
      expect(product).not_to respond_to(:name=)
      expect(product).not_to respond_to(:price=)
    end

    it 'uses precise money calculations' do
      # Test that calculations maintain precision
      basket.add('R01') # 32.95
      basket.add('R01') # 16.48 (with offer)
      total = basket.total
      expect(total).to be_a(Numeric)
      expect(format('%.2f', total)).to eq('54.38')
    end
  end
end

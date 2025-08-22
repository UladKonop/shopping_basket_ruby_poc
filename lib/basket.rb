# frozen_string_literal: true

require_relative 'catalogue'
require_relative 'delivery_service'
require_relative 'money'

# Basket class encapsulates basket logic and applies offers and delivery rules
class Basket
  def initialize(catalogue:, delivery_rules:, offers: [])
    @catalogue = catalogue.is_a?(Array) ? Catalogue.new(catalogue) : catalogue
    @delivery_service = DeliveryService.new(delivery_rules)
    @offers = offers
    @items = []
  end

  def add(product_code)
    product = @catalogue.find_by_code(product_code)
    raise ArgumentError, "Invalid product code: #{product_code}" unless product

    @items << product
  end

  def total
    items_after_offers = apply_offers(@items.dup)
    subtotal = calculate_subtotal(items_after_offers)
    delivery_charge = @delivery_service.calculate_charge(subtotal)

    (subtotal + delivery_charge).to_f
  end

  def items_count
    @items.size
  end

  def empty?
    @items.empty?
  end

  private

  def apply_offers(items)
    @offers.reduce(items) { |current_items, offer| offer.apply(current_items) }
  end

  def calculate_subtotal(items)
    items.reduce(Money.zero) { |sum, item| sum + Money.new(item.price) }
  end
end

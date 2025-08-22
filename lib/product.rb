# frozen_string_literal: true

# Represents a product in the catalogue
class Product
  attr_reader :code, :name, :price

  def initialize(code:, name:, price:)
    raise ArgumentError, 'Code cannot be nil or empty' if code.nil? || code.empty?
    raise ArgumentError, 'Name cannot be nil or empty' if name.nil? || name.empty?
    raise ArgumentError, 'Price must be non-negative' if price.nil? || price.negative?

    @code = code.freeze
    @name = name.freeze
    @price = price
  end

  def ==(other)
    other.is_a?(Product) &&
      code == other.code &&
      name == other.name &&
      price == other.price
  end

  def hash
    [code, name, price].hash
  end

  def to_s
    format("#{name} (#{code}): $%.2f", price)
  end
end

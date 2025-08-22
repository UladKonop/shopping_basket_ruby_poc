# frozen_string_literal: true

# Catalogue class for efficient product lookups
class Catalogue
  def initialize(products)
    @products_by_code = products.each_with_object({}) { |product, hash| hash[product.code] = product }
  end

  def find_by_code(code)
    @products_by_code[code]
  end

  def all_products
    @products_by_code.values
  end
end

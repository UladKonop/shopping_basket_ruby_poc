# frozen_string_literal: true

# Base class for offers using strategy pattern
class Offer
  def apply(items)
    # Should return modified items array
    # Subclasses should implement this method
    raise NotImplementedError, 'Subclasses must implement apply method'
  end

  protected

  # Helper method to find products by code
  def find_products_by_code(items, code)
    items.select { |item| item.code == code }
  end

  # Helper method to partition items by code
  def partition_by_code(items, code)
    items.partition { |item| item.code == code }
  end
end

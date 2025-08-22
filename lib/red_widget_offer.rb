# frozen_string_literal: true

require_relative 'offer'
require_relative 'product'
require_relative 'money'

# Buy one red widget, get the second half price
class RedWidgetOffer < Offer
  RED_CODE = 'R01'

  def apply(items)
    red_widgets, other_items = partition_by_code(items, RED_CODE)
    return items if red_widgets.size < 2

    discounted_reds = apply_discount_to_pairs(red_widgets)
    discounted_reds + other_items
  end

  private

  def apply_discount_to_pairs(red_widgets)
    red_widgets.each_with_index.map do |widget, index|
      if second_in_pair?(index)
        create_discounted_widget(widget)
      else
        widget
      end
    end
  end

  def second_in_pair?(index)
    index.odd?
  end

  def create_discounted_widget(widget)
    half_price = Money.new(widget.price).floor_to_cents / 2
    Product.new(
      code: widget.code,
      name: widget.name,
      price: half_price.to_f
    )
  end
end

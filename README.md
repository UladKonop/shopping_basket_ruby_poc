## Overview
A Ruby shopping basket system demonstrating clean architecture.

## 🚀 Features
- **Product Catalogue**: Red (R01 - $32.95), Green (G01 - $24.95), Blue (B01 - $7.95) Widgets
- **Tiered Delivery**: $4.95 (under $50), $2.95 ($50-$89.99), Free ($90+)
- **Red Widget Offer**: Buy one, get second half price
- **Extensible Design**: Easy to add new products, offers, and delivery rules

## 🧪 Usage

```bash
# Run example
ruby basket_example.rb

# Run tests
rspec spec/
```

### Example Output
```
Products: R01, G01 => Total: $60.85
Products: R01, R01 => Total: $54.38  (Red widget offer applied)
Products: B01, G01 => Total: $37.85
Products: B01, B01, R01, R01, R01 => Total: $98.28
```

## API

```ruby
# Initialize basket
basket = Basket.new(
  catalogue: CATALOGUE,
  delivery_rules: DELIVERY_RULES,
  offers: OFFERS
)

# Add products and calculate
basket.add('R01')              # Raises ArgumentError for invalid codes
basket.total                   # Returns Float with 2 decimal precision
basket.empty?                  # Boolean
basket.items_count             # Integer
```

## 🚀 Extending the System

### Add New Offer
```ruby
class BuyTwoGetOneFreeOffer < Offer
  def apply(items)
    # Custom logic here
  end
end
```

### Add New Product
```ruby
NEW_WIDGET = Product.new(code: 'N01', name: 'New Widget', price: 15.95)
```

### Configuration Files
- `lib/catalogue_data.rb` - Product definitions
- `lib/delivery_rules_data.rb` - Delivery rule thresholds
- `lib/offers_data.rb` - Active promotional offers

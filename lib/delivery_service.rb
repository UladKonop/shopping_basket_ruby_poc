# frozen_string_literal: true

require_relative 'money'

# Delivery service handles delivery charge calculation using strategy pattern
class DeliveryService
  def initialize(rules)
    @rules = rules.sort_by(&:threshold)
  end

  def calculate_charge(subtotal)
    rule = find_applicable_rule(subtotal)
    rule ? Money.new(rule.charge) : Money.zero
  end

  private

  def find_applicable_rule(amount)
    @rules.reverse.find { |rule| amount >= Money.new(rule.threshold) }
  end
end

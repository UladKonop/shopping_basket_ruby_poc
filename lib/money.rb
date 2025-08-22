# frozen_string_literal: true

require 'bigdecimal'
require 'bigdecimal/util'

# Money value object to handle currency calculations precisely
class Money
  include Comparable

  def initialize(amount)
    @amount = amount.is_a?(BigDecimal) ? amount : BigDecimal(amount.to_s)
  end

  def +(other)
    Money.new(@amount + other.to_bigdecimal)
  end

  def -(other)
    Money.new(@amount - other.to_bigdecimal)
  end

  def *(other)
    Money.new(@amount * BigDecimal(other.to_s))
  end

  def /(other)
    Money.new(@amount / BigDecimal(other.to_s))
  end

  def <=>(other)
    @amount <=> other.to_bigdecimal
  end

  def to_f
    @amount.round(2).to_f
  end

  def to_bigdecimal
    @amount
  end

  def zero?
    @amount.zero?
  end

  def self.zero
    new(0)
  end

  def floor_to_cents
    Money.new((@amount * 100).floor / 100.0)
  end
end

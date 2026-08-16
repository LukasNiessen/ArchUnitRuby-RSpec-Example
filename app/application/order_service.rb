# frozen_string_literal: true

require_relative '../domain/order'

class OrderService
  def call
    Order.new.total
  end
end


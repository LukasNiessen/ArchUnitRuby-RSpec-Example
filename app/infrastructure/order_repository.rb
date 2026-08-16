# frozen_string_literal: true

require 'json'
require_relative '../domain/order'

class OrderRepository
  def save(order)
    JSON.generate(total: order.total)
  end
end


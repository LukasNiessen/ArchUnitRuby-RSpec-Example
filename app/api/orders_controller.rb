# frozen_string_literal: true

require_relative '../application/order_service'
require_relative '../infrastructure/order_repository'

class OrdersController
  def show
    OrderService.new.call
  end
end


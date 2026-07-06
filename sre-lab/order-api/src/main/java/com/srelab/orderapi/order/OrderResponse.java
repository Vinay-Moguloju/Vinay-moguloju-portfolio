package com.srelab.orderapi.order;

import java.time.Instant;
import java.util.UUID;

public record OrderResponse(
    UUID id, String productName, int quantity, OrderStatus status, Instant createdAt) {

  static OrderResponse from(Order order) {
    return new OrderResponse(
        order.getId(),
        order.getProductName(),
        order.getQuantity(),
        order.getStatus(),
        order.getCreatedAt());
  }
}

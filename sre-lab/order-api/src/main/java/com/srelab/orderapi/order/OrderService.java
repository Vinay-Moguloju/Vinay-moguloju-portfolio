package com.srelab.orderapi.order;

import com.srelab.orderapi.exception.OrderNotFoundException;
import java.time.Instant;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class OrderService {

  private final OrderRepository orderRepository;

  public OrderService(OrderRepository orderRepository) {
    this.orderRepository = orderRepository;
  }

  @Transactional
  public OrderResponse createOrder(CreateOrderRequest request) {
    Order order =
        new Order(
            request.productName(),
            request.quantity(),
            OrderStatus.CONFIRMED,
            Instant.now());
    return OrderResponse.from(orderRepository.save(order));
  }

  @Transactional(readOnly = true)
  public OrderResponse getOrder(UUID id) {
    return orderRepository
        .findById(id)
        .map(OrderResponse::from)
        .orElseThrow(() -> new OrderNotFoundException(id));
  }
}

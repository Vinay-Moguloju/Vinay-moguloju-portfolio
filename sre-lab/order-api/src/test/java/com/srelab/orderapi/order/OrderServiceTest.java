package com.srelab.orderapi.order;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.srelab.orderapi.exception.OrderNotFoundException;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class OrderServiceTest {

  @Mock private OrderRepository orderRepository;

  @InjectMocks private OrderService orderService;

  @Test
  void createOrder_persistsAndReturnsConfirmedOrder() {
    when(orderRepository.save(any(Order.class)))
        .thenAnswer(invocation -> invocation.getArgument(0));

    OrderResponse response =
        orderService.createOrder(new CreateOrderRequest("SRE Lab Widget", 2));

    ArgumentCaptor<Order> captor = ArgumentCaptor.forClass(Order.class);
    verify(orderRepository).save(captor.capture());

    assertThat(captor.getValue().getProductName()).isEqualTo("SRE Lab Widget");
    assertThat(captor.getValue().getQuantity()).isEqualTo(2);
    assertThat(captor.getValue().getStatus()).isEqualTo(OrderStatus.CONFIRMED);
    assertThat(response.productName()).isEqualTo("SRE Lab Widget");
    assertThat(response.quantity()).isEqualTo(2);
    assertThat(response.status()).isEqualTo(OrderStatus.CONFIRMED);
  }

  @Test
  void getOrder_whenMissing_throwsNotFound() {
    UUID id = UUID.randomUUID();
    when(orderRepository.findById(id)).thenReturn(Optional.empty());

    assertThatThrownBy(() -> orderService.getOrder(id))
        .isInstanceOf(OrderNotFoundException.class)
        .hasMessageContaining(id.toString());
  }

  @Test
  void getOrder_whenPresent_returnsOrder() {
    UUID id = UUID.randomUUID();
    Order order = new Order("Monitor", 1, OrderStatus.CONFIRMED, Instant.now());
    when(orderRepository.findById(id)).thenReturn(Optional.of(order));

    OrderResponse response = orderService.getOrder(id);

    assertThat(response.productName()).isEqualTo("Monitor");
    assertThat(response.status()).isEqualTo(OrderStatus.CONFIRMED);
  }
}

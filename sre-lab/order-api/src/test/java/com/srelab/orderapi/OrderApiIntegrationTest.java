package com.srelab.orderapi;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.srelab.orderapi.config.FailStartupTrigger;
import com.srelab.orderapi.order.CreateOrderRequest;
import com.srelab.orderapi.order.OrderResponse;
import com.srelab.orderapi.order.OrderStatus;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.client.TestRestTemplate;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.test.context.TestPropertySource;

/**
 * Requires Postgres: {@code docker compose up -d} in sre-lab/order-api before running tests.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@TestPropertySource(properties = "app.fail-startup=false")
class OrderApiIntegrationTest {

  @LocalServerPort private int port;

  @Autowired private TestRestTemplate restTemplate;

  @Test
  void healthReadinessIsUpWithDatabase() {
    ResponseEntity<String> response =
        restTemplate.getForEntity(
            "http://localhost:" + port + "/actuator/health/readiness", String.class);

    assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
    assertThat(response.getBody()).contains("\"status\":\"UP\"");
  }

  @Test
  void prometheusEndpointExposesMetrics() {
    ResponseEntity<String> response =
        restTemplate.getForEntity(
            "http://localhost:" + port + "/actuator/prometheus", String.class);

    assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
    assertThat(response.getBody()).contains("jvm_memory_used_bytes");
  }

  @Test
  void createAndGetOrder_roundTrip() {
    ResponseEntity<OrderResponse> createResponse =
        restTemplate.postForEntity(
            "http://localhost:" + port + "/api/orders",
            new CreateOrderRequest("Integration Test Item", 3),
            OrderResponse.class);

    assertThat(createResponse.getStatusCode()).isEqualTo(HttpStatus.CREATED);
    assertThat(createResponse.getBody()).isNotNull();
    assertThat(createResponse.getBody().status()).isEqualTo(OrderStatus.CONFIRMED);

    ResponseEntity<OrderResponse> getResponse =
        restTemplate.exchange(
            "http://localhost:" + port + "/api/orders/" + createResponse.getBody().id(),
            HttpMethod.GET,
            HttpEntity.EMPTY,
            OrderResponse.class);

    assertThat(getResponse.getStatusCode()).isEqualTo(HttpStatus.OK);
    assertThat(getResponse.getBody()).isNotNull();
    assertThat(getResponse.getBody().productName()).isEqualTo("Integration Test Item");
    assertThat(getResponse.getBody().quantity()).isEqualTo(3);
  }

  @Test
  void failStartupTriggerThrowsWhenBeanIsCreated() {
    assertThatThrownBy(FailStartupTrigger::new)
        .isInstanceOf(IllegalStateException.class)
        .hasMessageContaining("FAIL_STARTUP=true");
  }
}

package com.srelab.orderapi.order;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;

public record CreateOrderRequest(
    @NotBlank(message = "productName is required") String productName,
    @Min(value = 1, message = "quantity must be at least 1") int quantity) {}

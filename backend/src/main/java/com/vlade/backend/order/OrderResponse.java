package com.vlade.backend.order;

import java.math.BigDecimal;
import java.time.Instant;

public record OrderResponse(
		Long id,
		String customerName,
		BigDecimal totalAmount,
		String currency,
		OrderStatus status,
		Instant createdAt) {

	public static OrderResponse from(Order order) {
		return new OrderResponse(
				order.getId(),
				order.getCustomerName(),
				order.getTotalAmount(),
				order.getCurrency(),
				order.getStatus(),
				order.getCreatedAt());
	}
}

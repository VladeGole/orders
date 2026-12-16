package com.vlade.backend.order;

import java.util.List;

public record OrderPageResponse(
		List<OrderResponse> items,
		int page,
		int size,
		long totalElements) {
}

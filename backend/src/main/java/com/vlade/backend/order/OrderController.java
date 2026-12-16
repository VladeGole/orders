package com.vlade.backend.order;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/orders")
public class OrderController {

	private static final int MAX_SIZE = 100;

	private final OrderService orderService;

	public OrderController(OrderService orderService) {
		this.orderService = orderService;
	}

	@GetMapping
	public ResponseEntity<OrderPageResponse> list(
			@RequestParam(defaultValue = "0") int page,
			@RequestParam(defaultValue = "20") int size) {
		if (page < 0 || size < 1 || size > MAX_SIZE) {
			throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
					"page must be >= 0 and size must be between 1 and " + MAX_SIZE);
		}
		return ResponseEntity.status(HttpStatus.OK).body(orderService.list(page, size));
	}

	@GetMapping("/{id}")
	public ResponseEntity<OrderResponse> get(@PathVariable Long id) {
		return ResponseEntity.status(HttpStatus.OK).body(orderService.get(id));
	}
}

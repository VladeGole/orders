package com.vlade.backend.order;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

@Service
public class OrderService {

	private final OrderRepository repository;

	public OrderService(OrderRepository repository) {
		this.repository = repository;
	}

	public OrderResponse get(Long id) {
		return repository.findById(id)
				.map(OrderResponse::from)
				.orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND,
						"Order " + id + " not found"));
	}

	public OrderPageResponse list(int page, int size) {
		Pageable pageable = PageRequest.of(page, size,
				Sort.by(Sort.Order.desc("createdAt"), Sort.Order.desc("id")));
		Page<Order> result = repository.findAll(pageable);
		return new OrderPageResponse(
				result.getContent().stream().map(OrderResponse::from).toList(),
				result.getNumber(),
				result.getSize(),
				result.getTotalElements());
	}
}

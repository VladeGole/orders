package com.vlade.backend.order;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.vlade.backend.TestcontainersConfiguration;
import java.math.BigDecimal;
import java.time.Instant;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

@SpringBootTest
@AutoConfigureMockMvc
@Import(TestcontainersConfiguration.class)
@Transactional
class OrderControllerTest {

	@Autowired
	private MockMvc mockMvc;

	@Autowired
	private OrderRepository orderRepository;

	private Order oldest;      // 2026-01-01, lowest id
	private Order jan3Lower;   // 2026-01-03, lower id of the pair
	private Order jan2;        // 2026-01-02
	private Order jan3Higher;  // 2026-01-03, higher id of the pair

	@BeforeEach
	void insertOrders() {
		oldest = save("Petar", "300.00", "RSD", OrderStatus.CANCELLED, "2026-01-01T00:00:00Z");
		jan3Lower = save("Marko", "20.00", "EUR", OrderStatus.COMPLETED, "2026-01-03T00:00:00Z");
		jan2 = save("Jelena", "0.00", "EUR", OrderStatus.PENDING, "2026-01-02T00:00:00Z");
		jan3Higher = save("Ana", "1500.50", "RSD", OrderStatus.PENDING, "2026-01-03T00:00:00Z");
	}

	@Test
	void firstPageIsNewestFirstWithStableIdTieBreak() throws Exception {
		mockMvc.perform(get("/api/orders").param("page", "0").param("size", "2"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.page").value(0))
				.andExpect(jsonPath("$.size").value(2))
				.andExpect(jsonPath("$.totalElements").value(4))
				.andExpect(jsonPath("$.items.length()").value(2))
				.andExpect(jsonPath("$.items[0].id").value(jan3Higher.getId()))
				.andExpect(jsonPath("$.items[0].customerName").value("Ana"))
				.andExpect(jsonPath("$.items[0].totalAmount").isNumber())
				.andExpect(jsonPath("$.items[0].totalAmount").value(1500.5))
				.andExpect(jsonPath("$.items[0].currency").value("RSD"))
				.andExpect(jsonPath("$.items[0].status").value("PENDING"))
				.andExpect(jsonPath("$.items[0].createdAt").value("2026-01-03T00:00:00Z"))
				.andExpect(jsonPath("$.items[1].id").value(jan3Lower.getId()))
				.andExpect(jsonPath("$.items[1].customerName").value("Marko"))
				.andExpect(jsonPath("$.items[1].totalAmount").isNumber())
				.andExpect(jsonPath("$.items[1].totalAmount").value(20.0))
				.andExpect(jsonPath("$.items[1].currency").value("EUR"))
				.andExpect(jsonPath("$.items[1].status").value("COMPLETED"))
				.andExpect(jsonPath("$.items[1].createdAt").value("2026-01-03T00:00:00Z"));
	}

	@Test
	void secondPageReturnsOlderOrders() throws Exception {
		mockMvc.perform(get("/api/orders").param("page", "1").param("size", "2"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.page").value(1))
				.andExpect(jsonPath("$.size").value(2))
				.andExpect(jsonPath("$.totalElements").value(4))
				.andExpect(jsonPath("$.items.length()").value(2))
				.andExpect(jsonPath("$.items[0].id").value(jan2.getId()))
				.andExpect(jsonPath("$.items[0].createdAt").value("2026-01-02T00:00:00Z"))
				.andExpect(jsonPath("$.items[1].id").value(oldest.getId()))
				.andExpect(jsonPath("$.items[1].createdAt").value("2026-01-01T00:00:00Z"));
	}

	@Test
	void defaultPageAndSizeReturnEveryOrderNewestFirst() throws Exception {
		mockMvc.perform(get("/api/orders"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.page").value(0))
				.andExpect(jsonPath("$.size").value(20))
				.andExpect(jsonPath("$.totalElements").value(4))
				.andExpect(jsonPath("$.items.length()").value(4))
				.andExpect(jsonPath("$.items[0].id").value(jan3Higher.getId()))
				.andExpect(jsonPath("$.items[1].id").value(jan3Lower.getId()))
				.andExpect(jsonPath("$.items[2].id").value(jan2.getId()))
				.andExpect(jsonPath("$.items[3].id").value(oldest.getId()));
	}

	@Test
	void rejectsPageAndSizeOutsideTheAllowedRange() throws Exception {
		mockMvc.perform(get("/api/orders").param("page", "-1"))
				.andExpect(status().isBadRequest());
		mockMvc.perform(get("/api/orders").param("size", "0"))
				.andExpect(status().isBadRequest());
		mockMvc.perform(get("/api/orders").param("size", "101"))
				.andExpect(status().isBadRequest());
	}

	@Test
	void emptyTableReturnsEmptyItems() throws Exception {
		// @BeforeEach inserts four orders; remove them so the table is empty.
		// The test is @Transactional, so this is rolled back afterwards.
		orderRepository.deleteAllInBatch();

		mockMvc.perform(get("/api/orders"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.items").isArray())
				.andExpect(jsonPath("$.items").isEmpty())
				.andExpect(jsonPath("$.page").value(0))
				.andExpect(jsonPath("$.size").value(20))
				.andExpect(jsonPath("$.totalElements").value(0));
	}

	@Test
	void returnsSingleOrderById() throws Exception {
		mockMvc.perform(get("/api/orders/{id}", jan3Higher.getId()))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.id").value(jan3Higher.getId()))
				.andExpect(jsonPath("$.customerName").value("Ana"))
				.andExpect(jsonPath("$.totalAmount").value(1500.5))
				.andExpect(jsonPath("$.currency").value("RSD"))
				.andExpect(jsonPath("$.status").value("PENDING"))
				.andExpect(jsonPath("$.createdAt").value("2026-01-03T00:00:00Z"));
	}

	@Test
	void unknownOrderIdReturnsNotFound() throws Exception {
		long missingId = jan3Higher.getId() + 1000;
		mockMvc.perform(get("/api/orders/{id}", missingId))
				.andExpect(status().isNotFound());
	}

	private Order save(String customerName, String totalAmount, String currency,
			OrderStatus status, String createdAt) {
		Order order = new Order();
		order.setCustomerName(customerName);
		order.setTotalAmount(new BigDecimal(totalAmount));
		order.setCurrency(currency);
		order.setStatus(status);
		order.setCreatedAt(Instant.parse(createdAt));
		return orderRepository.saveAndFlush(order);
	}
}

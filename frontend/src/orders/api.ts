// Tipovi prate Java record-e iz backend-a (OrderResponse, OrderPageResponse).

export type OrderStatus = 'PENDING' | 'COMPLETED' | 'CANCELLED'

export type OrderResponse = {
  id: number
  customerName: string
  totalAmount: number
  currency: string
  status: OrderStatus
  createdAt: string
}

export type OrderPageResponse = {
  items: OrderResponse[]
  page: number
  size: number
  totalElements: number
}

export async function fetchOrders(page: number, size: number): Promise<OrderPageResponse> {
  const response = await fetch(`/api/orders?page=${page}&size=${size}`)
  // fetch ne baca grešku za 4xx/5xx odgovore, pa to proveravamo sami.
  // Bačena greška je ono po čemu TanStack Query zna da je zahtev pao (isError).
  if (!response.ok) {
    throw new Error(`Zahtev nije uspeo: ${response.status}`)
  }
  return response.json()
}

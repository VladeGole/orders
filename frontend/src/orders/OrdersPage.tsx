import { keepPreviousData, useQuery } from '@tanstack/react-query'
import { useState } from 'react'
import { fetchOrders } from './api'

const PAGE_SIZE = 20

function OrdersPage() {
  // page je nula-indeksiran, kao u API-ju; korisniku prikazujemo page + 1.
  const [page, setPage] = useState(0)

  const { data, isPending, isError, refetch, isFetching } = useQuery({
    queryKey: ['orders', page, PAGE_SIZE],
    queryFn: () => fetchOrders(page, PAGE_SIZE),
    // Dok se učitava nova strana, i dalje prikazujemo podatke prethodne strane,
    // da tabela ne nestane i ne trepće pri svakom kliku.
    placeholderData: keepPreviousData,
    // Bez ovoga TanStack pauzira zahtev kad nema mreže: nema greške, a u tabeli
    // ostaju redovi prethodne strane. Ovako zahtev padne i vidi se poruka o grešci.
    networkMode: 'always',
  })

  // Sadržaj ispod naslova zavisi od stanja, a naslov se vidi uvek.
  function renderContent() {
    if (isPending) {
      return <p className="status-message">Učitavanje...</p>
    }

    if (isError) {
      return (
        <div className="status-message">
          <p>Greška pri učitavanju porudžbina.</p>
          <button type="button" onClick={() => refetch()}>
            Pokušaj ponovo
          </button>
        </div>
      )
    }

    if (data.items.length === 0) {
      return <p className="status-message">Nema porudžbina.</p>
    }

    const totalPages = Math.ceil(data.totalElements / PAGE_SIZE)
    const isFirstPage = page === 0
    const isLastPage = page >= totalPages - 1

    return (
      <>
        <table className="orders-table">
          <thead>
            <tr>
              <th>Kupac</th>
              <th className="amount">Iznos</th>
              <th>Valuta</th>
              <th>Status</th>
            </tr>
          </thead>
          <tbody>
            {data.items.map((order) => (
              <tr key={order.id}>
                <td>{order.customerName}</td>
                <td className="amount">{order.totalAmount.toFixed(2)}</td>
                <td>{order.currency}</td>
                <td>{order.status}</td>
              </tr>
            ))}
          </tbody>
        </table>

        <div className="pagination">
          <button
            type="button"
            onClick={() => setPage(page - 1)}
            disabled={isFirstPage || isFetching}
          >
            Prethodna
          </button>
          <span>
            Strana {page + 1} od {totalPages}
          </span>
          <button
            type="button"
            onClick={() => setPage(page + 1)}
            disabled={isLastPage || isFetching}
          >
            Sledeća
          </button>
        </div>
      </>
    )
  }

  return (
    <main className="orders-page">
      <h1>Porudžbine</h1>
      {renderContent()}
    </main>
  )
}

export default OrdersPage

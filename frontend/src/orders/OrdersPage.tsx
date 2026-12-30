import { keepPreviousData, useQuery } from '@tanstack/react-query'
import { useEffect } from 'react'
import { fetchOrders } from './api'
import { usePageParam } from './usePageParam'

const PAGE_SIZE = 20

function OrdersPage() {
  // page broji od 1, kao u adresi i na ekranu. API broji od 0, pa šaljemo page - 1.
  const { page, goToPage, correctPage } = usePageParam()

  const { data, isPending, isError, refetch, isFetching, isPlaceholderData } = useQuery({
    queryKey: ['orders', page, PAGE_SIZE],
    queryFn: () => fetchOrders(page - 1, PAGE_SIZE),
    // Dok se učitava nova strana, i dalje prikazujemo podatke prethodne strane,
    // da tabela ne nestane i ne trepće pri svakom kliku.
    placeholderData: keepPreviousData,
    // Bez ovoga TanStack pauzira zahtev kad nema mreže: nema greške, a u tabeli
    // ostaju redovi prethodne strane. Ovako zahtev padne i vidi se poruka o grešci.
    networkMode: 'always',
  })

  // I kad nema porudžbina postoji strana 1. Dok podaci ne stignu, vrednost se ne koristi.
  const totalPages = data ? Math.max(1, Math.ceil(data.totalElements / PAGE_SIZE)) : 1

  // Strana iz adrese ne postoji (npr. ?page=999) → prelazimo na poslednju.
  // Placeholder podaci pripadaju prethodnoj strani, pa po njima ne odlučujemo.
  useEffect(() => {
    if (data && !isPlaceholderData && page > totalPages) {
      correctPage(totalPages)
    }
  }, [data, isPlaceholderData, page, totalPages, correctPage])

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

    if (data.totalElements === 0) {
      return <p className="status-message">Nema porudžbina.</p>
    }

    // Porudžbine postoje, a strana je prazna: upravo prelazimo na poslednju.
    if (data.items.length === 0) {
      return <p className="status-message">Učitavanje...</p>
    }

    const isFirstPage = page === 1
    const isLastPage = page >= totalPages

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
            onClick={() => goToPage(page - 1)}
            disabled={isFirstPage || isFetching}
          >
            Prethodna
          </button>
          <span>
            Strana {page} od {totalPages}
          </span>
          <button
            type="button"
            onClick={() => goToPage(page + 1)}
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

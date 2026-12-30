// Trenutna strana se čuva u adresi (?page=7). Broji se od 1, kao što korisnik vidi.
import { useEffect, useState } from 'react'

// Gornja granica: za ogromne brojeve backend vraća grešku umesto prazne strane.
const MAX_PAGE = 1_000_000

function readPageFromUrl(): number {
  const value = new URLSearchParams(window.location.search).get('page')
  // Prihvatamo samo cifre: "abc", "-1" i "2.5" nisu broj strane.
  if (value === null || !/^\d+$/.test(value)) {
    return 1
  }
  const page = Number(value)
  if (page < 1) {
    return 1
  }
  return Math.min(page, MAX_PAGE)
}

// Trenutna adresa sa zadatom stranom; ostali delovi adrese ostaju isti.
function buildUrl(page: number) {
  const url = new URL(window.location.href)
  url.searchParams.set('page', String(page))
  return url
}

export function usePageParam() {
  const [page, setPage] = useState(readPageFromUrl)

  // "popstate" se dešava na dugmad "nazad" i "napred": adresa je već promenjena,
  // pa iz nje ponovo čitamo stranu.
  useEffect(() => {
    function handlePopState() {
      setPage(readPageFromUrl())
    }
    window.addEventListener('popstate', handlePopState)
    return () => window.removeEventListener('popstate', handlePopState)
  }, [])

  // Usklađuje adresu sa stranom (npr. ?page=abc postaje ?page=1).
  // replaceState menja adresu bez novog koraka u istoriji.
  useEffect(() => {
    window.history.replaceState(null, '', buildUrl(page))
  }, [page])

  // Korisnik menja stranu: pushState dodaje korak u istoriju, da "nazad" radi.
  function goToPage(newPage: number) {
    window.history.pushState(null, '', buildUrl(newPage))
    setPage(newPage)
  }

  // correctPage je za ispravku nepostojeće strane: menja stranu bez novog koraka
  // u istoriji (adresu prepiše efekat iznad).
  return { page, goToPage, correctPage: setPage }
}

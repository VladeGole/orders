# 002 — Stranica sa listom porudžbina (frontend)

## Context
Backend već ima `GET /api/orders?page=&size=` (plan 001) koji vraća `OrderPageResponse { items, page, size, totalElements }`, a `items` su `OrderResponse { id, customerName, totalAmount, currency, status, createdAt }`. Frontend je još Vite početni šablon. Cilj: stranica koja prikazuje porudžbine u tabeli (customerName, totalAmount, currency, status) sa paginacijom Prethodna/Sledeća. Backend se ne menja.

## Odluke (dogovoreno)
- Učitavanje preko TanStack Query (pravilo iz frontend/AGENTS.md) → dodaje se `@tanstack/react-query`.
- Nema router-a: `App.tsx` prikazuje stranicu porudžbina; šablon Vite-a se briše.
- Tabela: Kupac | Iznos | Valuta | Status. Iznos `totalAmount.toFixed(2)` (npr. `1500.50`), status kako stiže (`PENDING`, `COMPLETED`, `CANCELLED`).
- 20 po strani. Ispod tabele: `Prethodna` · `Strana X od Y` · `Sledeća`. Prethodna onemogućena na prvoj, Sledeća na poslednjoj. `Y = Math.ceil(totalElements / size)`. Strana se čuva samo u `useState` (osvežavanje vraća na stranu 1). Ovo čuvanje strane je zamenjeno planom 003 (strana je u adresi). API je nula-indeksiran (`page=0`), korisniku se prikazuje od 1.
- Naslov "Porudžbine" je vidljiv u svim stanjima (učitavanje, greška, prazno, tabela).
- `networkMode: 'always'` u `useQuery`: bez mreže TanStack inače pauzira zahtev, pa nema greške i ostaju redovi prethodne strane.
- Tri stanja: učitavanje ("Učitavanje..."), prazno ("Nema porudžbina."), greška ("Greška pri učitavanju porudžbina." + dugme "Pokušaj ponovo" → `refetch()`).

## Fajlovi (sve u frontend/, osim plana)
- `package.json`, `package-lock.json` — `npm install @tanstack/react-query`.
- `src/main.tsx` — `new QueryClient()` sa podrazumevanim podešavanjima, `<QueryClientProvider>` oko `<App />`.
- `src/orders/api.ts` (novo) — TypeScript tipovi `OrderResponse`, `OrderPageResponse`, `OrderStatus` (prema Java record-ima) i `fetchOrders(page, size)`: `fetch('/api/orders?page=..&size=..')`, ako `!response.ok` baca `Error` (fetch sam ne baca na 4xx/5xx), inače `response.json()`.
- `src/orders/OrdersPage.tsx` (novo) — `useState(0)` za stranu; `useQuery({ queryKey: ['orders', page, PAGE_SIZE], queryFn: () => fetchOrders(page, PAGE_SIZE), placeholderData: keepPreviousData, networkMode: 'always' })`. `keepPreviousData` ostavlja staru tabelu dok se nova strana učitava (bez treptanja). `<h1>` se piše jednom, a `renderContent()` vraća sadržaj ispod njega. Redosled renderovanja: isPending → isError → prazno → tabela + paginacija. Ključ reda u tabeli je `order.id`. Dugmad su onemogućena i dok traje učitavanje (`isFetching`), da brzi klikovi ne preskoče strane.
- `src/App.tsx` — samo `return <OrdersPage />`.
- `src/App.css` — zamenjen stilovima za tabelu i paginaciju.
- `src/index.css` — uklonjeni stilovi šablona; zadržane boje/fontovi (`:root`, tamna tema).
- Obrisano: `src/assets/hero.png`, `src/assets/react.svg`, `src/assets/vite.svg`, `public/icons.svg` (koristio ih je samo šablon), pa i prazan folder `src/assets/`. `public/favicon.svg` ostaje.

Backend: nijedan fajl se ne menja.

## Provera
1. U `frontend/`: `npm run build` i `npm run lint`.
2. Browser:
   - Pokretanje: `docker compose up -d` (root), seed ako baza nema podatke (`scripts/seed-orders.ps1`), `.\mvnw.cmd spring-boot:run` u backend/, `npm run dev` u frontend/, otvoriti `http://localhost:5173`.
   - Prva strana: 20 redova, najnovije prve; "Strana 1 od 50" (za 1000 porudžbina); Prethodna onemogućena. Network: `/api/orders?page=0&size=20`, 200.
   - Sledeća → "Strana 2 od 50", zahtev `page=1`; Prethodna → nazad na stranu 1. Na poslednjoj strani Sledeća onemogućena.
   - Greška: zaustaviti backend pa kliknuti Sledeća ili osvežiti (poruka stiže posle nekoliko sekundi zbog 3 ponovna pokušaja), ili DevTools → Network → "Offline". "Pokušaj ponovo" vraća tabelu kad backend ponovo radi.
   - Prazno stanje se ne proverava u browseru (zahtevalo bi brisanje podataka).

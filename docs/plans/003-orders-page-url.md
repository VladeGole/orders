# 003 — Strana paginacije u adresi browsera (frontend)

## Context
Strana liste porudžbina se čuvala samo u `useState` (plan 002), pa je osvežavanje vraćalo na prvu, a dugme "nazad" nije pamtilo strane. Cilj: strana je u adresi (`?page=7`), preživljava osvežavanje i radi sa "nazad"/"napred". Adresa broji od 1, backend od 0. Backend se ne menja.

## Odluke (dogovoreno)
- Bez router-a i bez novih biblioteka: ugrađeni History API (`URLSearchParams`, `pushState`, `replaceState`, događaj `popstate`).
- Neispravna vrednost (`abc`, `-1`, `0`, `2.5`, prazno) → strana 1, adresa se prepisuje u `?page=1`.
- Strana veća od poslednje (`999`) → poslednja strana, adresa se prepisuje.
- Prepisivanje adrese ide preko `replaceState` (bez novog koraka u istoriji); samo klik na Prethodna/Sledeća dodaje korak (`pushState`).
- Adresa bez `?page=` prikazuje stranu 1 i dopunjuje se u `?page=1`.
- Ako nema nijedne porudžbine, svaka strana se svodi na 1.
- Ogroman broj (`99999999999`) se pre slanja ograničava na 1 000 000, inače bi backend vratio grešku umesto prazne strane. Zatim važi pravilo "na poslednju".

## Fajlovi
- `frontend/src/orders/usePageParam.ts` (novo) — čitanje i pisanje `?page=`, `popstate`; vraća `page` (od 1), `goToPage` (dodaje korak u istoriju) i `correctPage` (ne dodaje).
- `frontend/src/orders/OrdersPage.tsx` — koristi `usePageParam`; `fetchOrders(page - 1, ...)`; nepostojeću stranu ispravlja na poslednju (ne na osnovu placeholder podataka); "Nema porudžbina." samo kad je `totalElements === 0`.

## Provera
1. U `frontend/`: `npm run build` i `npm run lint`.
2. Browser (1000 porudžbina = 50 strana):

| Šta uraditi | Očekivano |
|---|---|
| Otvoriti `http://localhost:5173/` | strana 1, adresa postaje `?page=1` |
| Otvoriti `?page=5`, pritisnuti F5 | ostaje "Strana 5 od 50"; zahtev `page=4` |
| `?page=7` → Sledeća → "nazad" → "napred" | 8, zatim 7, zatim 8; adresa i tabela se slažu |
| `?page=abc`, `?page=-1`, `?page=0`, `?page=2.5`, `?page=` | strana 1, adresa `?page=1` |
| `?page=999`, `?page=99999999999` | "Strana 50 od 50", adresa `?page=50`, Sledeća onemogućena |
| Posle `?page=999` kliknuti "nazad" | vraća na ono pre toga, bez petlje nazad na 999 |

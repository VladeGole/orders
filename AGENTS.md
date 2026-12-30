# Orders — kontekst projekta

Aplikacija za porudžbine. Razvoj na Windowsu (PowerShell).

## Struktura
- backend/ — Spring Boot 4, Java 21, Maven wrapper. Pravila: backend/AGENTS.md
- frontend/ — React + TypeScript + Vite. Poziva backend preko proxy-ja /api.
- docker-compose.yml — PostgreSQL 17 za lokalni razvoj.
- docs/plans/ — planovi zadataka (001-..., 002-...).

## Komande
- Testovi backend-a: u backend/ pokreni `.\mvnw.cmd clean test`. Docker mora da radi (Testcontainers).
- Lokalna baza: `docker compose up -d` (iz root-a).
- Backend: u backend/ pokreni `.\mvnw.cmd spring-boot:run`.
- Frontend: u frontend/ pokreni `npm run dev`.

## Način rada
- Pre netrivijalnog zadatka navedi pretpostavke koje bi morao da napraviš. Pitaj me za svaku koja menja dizajn, model podataka ili API. Ako je zahtev dvosmislen, pitaj; ne biraj sam najverovatnije tumačenje.
- Ako se moj zahtev ne slaže sa planom ili postojećim kodom, pitaj me pre nego što odlučiš.
- Menjaj samo fajlove potrebne za zadatak. Za sve ostalo prvo pitaj.
- Ako zadatak ima plan u docs/plans i tokom rada se odluka promeni, ažuriraj taj plan. Mali zadaci bez plana ne traže novi plan.
- Fajlove menjaj direktno (alatom za izmenu fajlova), ne menjaj nikad fajlove preko skripti (PowerShell, Phyton, sed). Razlog moram da vidim diff pre nego sto odobrim izmenu.
- Gotovo znači: provera iz AGENTS.md dela projekta na kom radis (backend/ ili frontend/) prolazi. Prikazi stvarni rezultat
- Ne menjaj postojeće testove da bi prošli. Ako test pada, objasni zašto i pitaj.
- Ne pravi commit i ne radi push.
- Ne briši podatke: bez `docker compose down -v`, bez brisanja baze ili volume-a.
- Piši najjednostavniji kod koji rešava zadatak; ja sam junior i moram da razumem sve što ulazi u projekat. Izbegavaj napredne konstrukcije ako postoji jednostavnije rešenje. Kad je nešto napredno neophodno, objasni ga kratkim komentarom u kodu.

Dobro postavljeno pitanje je bolji ishod od samouverene pogrešne implementacije.
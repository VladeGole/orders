# Frontend -- pravila
React + TypeScript + Vite; backend se poziva preko /api.

## Odluke
- Podaci sa servera se ucitavaju preko TanStack Query, ne rucno sa useState + useEffect. Razlog: TanStack sam resava ucitavanje, greske, kesiranje i redosled odgovora.
- Svaki prikaz podataka sa servera obradjuje tri stanja: ucitavanje, prazno(nema podataka) i greske. Razlog: inace se napravi samo situacija kada sve radi.

## Provera
Gotovo znaci: u frontend/ prolaze npm run build i npm run lint. Pokazi stvarni izlaz
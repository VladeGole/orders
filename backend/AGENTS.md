# Backend — pravila

Spring Boot 4, Java 21, JPA/Hibernate, Flyway, PostgreSQL 17.
Uzor za nove funkcije: paket com.vlade.backend.order (OrderController, OrderService, OrderRepository, OrderControllerTest).

## Struktura
- Svaka funkcija u svom paketu (npr. order/): Controller → Service → Repository.
- Kontroler ne poziva repozitorijum direktno; ide preko servisa.

## Baza i migracije
- Šema se menja isključivo kroz Flyway migracije (src/main/resources/db/migration). spring.jpa.hibernate.ddl-auto ostaje validate.
- Izvršenu migraciju (V1, V2…) nikad ne menjati; svaka promena je nova migracija sa sledećim brojem. Razlog: Flyway proverava kontrolni zbir i odbija pokretanje ako se fajl promenio.
- Migracije sadrže samo šemu, bez INSERT-a test podataka. Razlog: izvršavaju se i u produkciji.
- Kodovi fiksne dužine (valuta i sl.): VARCHAR(n) + CHECK na format, ne CHAR(n). Razlog: CHAR dopunjuje razmacima i Hibernate validate ga ne mapira na String.
- Novac: NUMERIC u bazi, BigDecimal u Javi, nikad float/double. Razlog: greške u zaokruživanju.
- Vreme: TIMESTAMPTZ u bazi, Instant u Javi (UTC). Razlog: bez dvosmislenosti vremenskih zona.

## Java kod
- DTO-ovi (zahtevi i odgovori API-ja) su Java record.
- JPA entiteti su klase sa Lombok @Getter, @Setter, @NoArgsConstructor. Bez @Data. Razlog: @Data pravi equals/hashCode koji kod entiteta izaziva greške.
- Entitet se nikad ne vraća iz API-ja; uvek preko DTO-a. Razlog: API je ugovor nezavisan od šeme baze.
- Svaki endpoint vraća ResponseEntity<...>, uvek u obliku ResponseEntity.status(...).body(...). Razlog: doslednost, status je uvek vidljiv u kodu.
  - 200: ResponseEntity.status(HttpStatus.OK).body(response)
  - 201: ResponseEntity.status(HttpStatus.CREATED).location(uri).body(response)
  - 204: ResponseEntity.status(HttpStatus.NO_CONTENT).build()
  - Ne koristiti skraćenice ResponseEntity.ok(...) ni ResponseEntity.created(...).

## Testovi
- Testovi baze koriste Testcontainers sa PostgreSQL-om (TestcontainersConfiguration), ne H2. Za @DataJpaTest: @AutoConfigureTestDatabase(replace = NONE) + @Import(TestcontainersConfiguration.class). Razlog: H2 se ponaša drugačije od Postgresa.
- Docker image-i sa fiksnom verzijom (postgres:17), nikad latest; ista verzija u testovima i u docker-compose.yml. Razlog: latest se menja sam od sebe.
- Test sam ubacuje podatke koji mu trebaju; ne zavisi od migracija ni od drugih testova.
- Testovi nikad ne proveravaju fiksne id vrednosti (1, 2, 3); koristi id koji baza vrati pri čuvanju. Razlog: brojač se ne vraća posle rollback-a.

## Provera
- Gotovo znači: u backend/ prolazi `.\mvnw.cmd clean test`. Docker mora da radi (Testcontainers).
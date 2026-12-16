-- Seed: 1000 test porudzbina za LOKALNU bazu (docker-compose.yml, baza "orders").
--
-- * Radi samo ako je tabela orders prazna; inace ne menja nista i ispise zasto.
-- * Deterministicno: nema random()/now(); sve se izvodi iz hashtextextended(i, fiksni seed)
--   i fiksnog datuma-sidra, pa svako pokretanje na praznoj tabeli daje iste podatke.
-- * Pokretanje: .\scripts\seed-orders.ps1 (iz root-a repoa).
--
-- Fajl je UTF-8 (dijakritici i cirilica).

\set ON_ERROR_STOP on

DO $seed$
DECLARE
    anchor     CONSTANT date    := DATE '2026-12-12';  -- "danas" za potrebe seed-a
    span_days  CONSTANT integer := 548;                -- ~18 meseci unazad
    seed_key   CONSTANT bigint  := 20261212;
    existing   bigint;
    inserted   bigint;
BEGIN
    IF current_database() <> 'orders' THEN
        RAISE EXCEPTION 'Seed je predvidjen samo za lokalnu bazu "orders", a povezan si na "%".', current_database();
    END IF;

    LOCK TABLE orders IN SHARE ROW EXCLUSIVE MODE;

    SELECT count(*) INTO existing FROM orders;
    IF existing > 0 THEN
        RAISE NOTICE 'SEED PRESKOCEN: tabela orders vec ima % redova. Skripta puni samo praznu tabelu i ne meša seed podatke sa postojecim. Za svez seed sam resetuj lokalnu bazu pa pokreni ponovo.', existing;
        RETURN;
    END IF;

    WITH
    days AS (
        SELECT d::date AS day, extract(isodow FROM d) >= 6 AS weekend
        FROM generate_series(anchor - span_days, anchor - 1, interval '1 day') AS d
    ),
    weekdays AS (
        SELECT array_agg(day ORDER BY day) AS arr FROM days WHERE NOT weekend
    ),
    weekends AS (
        SELECT array_agg(day ORDER BY day) AS arr FROM days WHERE weekend
    ),
    base AS (
        SELECT
            i,
            (hashtextextended(i::text || ':status', seed_key)   & 9223372036854775807) AS h_status,
            (hashtextextended(i::text || ':weekend', seed_key)  & 9223372036854775807) AS h_weekend,
            (hashtextextended(i::text || ':day', seed_key)      & 9223372036854775807) AS h_day,
            (hashtextextended(i::text || ':time', seed_key)     & 9223372036854775807) AS h_time,
            (hashtextextended(i::text || ':currency', seed_key) & 9223372036854775807) AS h_cur,
            (hashtextextended(i::text || ':amount', seed_key)   & 9223372036854775807) AS h_amount,
            (hashtextextended(i::text || ':script', seed_key)   & 9223372036854775807) AS h_script,
            (hashtextextended(i::text || ':first', seed_key)    & 9223372036854775807) AS h_first,
            (hashtextextended(i::text || ':last', seed_key)     & 9223372036854775807) AS h_last
        FROM generate_series(1, 1000) AS i
    ),
    ranked AS (
        -- tacna raspodela statusa: 700 COMPLETED / 200 PENDING / 100 CANCELLED
        SELECT b.*, row_number() OVER (ORDER BY h_status, i) AS status_rank
        FROM base b
    ),
    names AS (
        SELECT
            ARRAY['Marko','Nikola','Stefan','Luka','Milan','Aleksandar','Jovan','Petar','Nemanja','Đorđe',
                  'Žarko','Željko','Ćiril','Čedomir','Dušan','Ivan','Miloš','Vuk','Ana','Marija',
                  'Jelena','Milica','Ivana','Tijana','Jovana','Katarina','Sara','Nataša','Snežana','Dragana',
                  'Biljana','Tamara','Mirjana','Sanja','Teodora','Anđela','Đurđina','Šaban','Žaklina','Ćamil'] AS first_lat,
            ARRAY['Petrović','Jovanović','Nikolić','Marković','Đorđević','Stojanović','Ilić','Stanković','Pavlović','Milošević',
                  'Popović','Šćepanović','Čolić','Ćirić','Živković','Kostić','Lazić','Savić','Todorović','Božić',
                  'Mitrović','Simić','Vasić','Radović','Kovačević','Đurić','Šaranović','Žugić','Ćosić','Janković',
                  'Mihajlović','Obradović','Lukić','Tomić','Stević','Vuković','Knežević','Filipović','Matić','Rakić'] AS last_lat,
            ARRAY['Марко','Никола','Стефан','Лука','Милан','Александар','Јован','Петар','Ђорђе','Жарко',
                  'Ана','Марија','Јелена','Милица','Љиљана','Тијана','Катарина','Наташа','Снежана','Драгана'] AS first_cyr,
            ARRAY['Петровић','Јовановић','Николић','Марковић','Ђорђевић','Стојановић','Илић','Станковић','Шћепановић','Ћирић',
                  'Живковић','Костић','Лазић','Савић','Тодоровић','Божић','Митровић','Симић','Васић','Љубисављевић'] AS last_cyr
    ),
    prepared AS (
        SELECT
            r.i,
            CASE r.i
                WHEN 2 THEN 'Đorđe Šćepanović'
                WHEN 3 THEN 'Љиљана Јовановић'
                WHEN 4 THEN 'Žarko Čolić'
                WHEN 5 THEN 'Ђорђе Шћепановић'
                WHEN 6 THEN 'Nikola Đurđević-Ćirić'
                WHEN 7 THEN left(repeat('Šćepanović-Đurđević-', 20), 199)   -- 199 znakova, limit je 200
                ELSE CASE WHEN r.h_script % 100 < 15
                          THEN n.first_cyr[1 + (r.h_first % cardinality(n.first_cyr))::int]
                               || ' ' || n.last_cyr[1 + (r.h_last % cardinality(n.last_cyr))::int]
                          ELSE n.first_lat[1 + (r.h_first % cardinality(n.first_lat))::int]
                               || ' ' || n.last_lat[1 + (r.h_last % cardinality(n.last_lat))::int]
                     END
            END AS customer_name,
            CASE WHEN r.h_cur % 100 < 80 THEN 'RSD' ELSE 'EUR' END AS currency,
            r.h_amount,
            CASE WHEN r.status_rank <= 700 THEN 'COMPLETED'
                 WHEN r.status_rank <= 900 THEN 'PENDING'
                 ELSE 'CANCELLED' END AS status,
            CASE
                -- 20 porudzbina sa potpuno istim created_at (ponedeljak, unutar opsega)
                WHEN r.i BETWEEN 101 AND 120 THEN TIMESTAMPTZ '2026-06-15 10:30:00+00'
                ELSE ((CASE WHEN r.h_weekend % 100 < 15   -- ~15% vikend, ~85% radni dan
                            THEN we.arr[1 + (r.h_day % cardinality(we.arr))::int]
                            ELSE wd.arr[1 + (r.h_day % cardinality(wd.arr))::int]
                       END)::timestamp + (r.h_time % 86400) * interval '1 second') AT TIME ZONE 'UTC'
            END AS created_at
        FROM ranked r
        CROSS JOIN names n
        CROSS JOIN weekdays wd
        CROSS JOIN weekends we
    )
    INSERT INTO orders (customer_name, total_amount, currency, status, created_at)
    SELECT
        customer_name,
        CASE
            WHEN i = 1 THEN 0.00                                           -- porudzbina sa iznosom 0.00
            WHEN currency = 'RSD' THEN round(500 + (h_amount % 14950001) / 100.0, 2)   -- 500.00 - 150000.00
            ELSE round(5 + (h_amount % 149501) / 100.0, 2)                              -- 5.00 - 1500.00
        END,
        currency,
        status,
        created_at
    FROM prepared
    ORDER BY i;

    GET DIAGNOSTICS inserted = ROW_COUNT;
    RAISE NOTICE 'SEED IZVRSEN: ubaceno % porudzbina.', inserted;
END
$seed$;

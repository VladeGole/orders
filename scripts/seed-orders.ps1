# Puni LOKALNU bazu (docker-compose.yml, servis "db") sa 1000 test porudzbina.
# Radi samo ako je tabela orders prazna. Ne prima host/konekciju: koristi iskljucivo
# Postgres kontejner iz docker-compose.yml u root-u repoa.
#
# Pokretanje (iz root-a repoa):  .\scripts\seed-orders.ps1

$ErrorActionPreference = 'Stop'

$root    = Split-Path -Parent $PSScriptRoot
$sqlFile = Join-Path $PSScriptRoot 'seed-orders.sql'
$remote  = '/tmp/seed-orders.sql'
$psql    = @('-U', 'postgres', '-d', 'orders', '-v', 'ON_ERROR_STOP=1')

Set-Location $root

# 1) Da li kontejner "db" iz docker-compose.yml radi?
$running = docker compose ps --status running --services
if (-not ($running -contains 'db')) {
    Write-Host 'Kontejner "db" ne radi. Pokreni ga: docker compose up -d  (pa ponovi). Nista nije menjano.'
    exit 1
}

# 2) Prazna tabela? Ako nije, ne radimo nista i kazemo zasto.
$tableName = docker compose exec -T db psql @psql -tA -c "SELECT to_regclass('public.orders')"
if ($LASTEXITCODE -ne 0) {
    Write-Host 'Provera tabele orders nije uspela (psql greska, vidi iznad). Nista nije menjano.'
    exit 1
}
if (-not $tableName -or -not $tableName.Trim()) {
    Write-Host 'Tabela orders ne postoji. Pokreni backend da Flyway napravi semu, pa pokreni seed ponovo.'
    exit 1
}
$existing = [int](docker compose exec -T db psql @psql -tA -c 'SELECT count(*) FROM orders').Trim()
if ($existing -gt 0) {
    Write-Host "SEED PRESKOCEN: tabela orders vec ima $existing redova."
    Write-Host 'Skripta puni samo praznu tabelu i ne mesa seed podatke sa postojecim. Za svez seed sam resetuj lokalnu bazu pa pokreni ponovo.'
} else {
    # Fajl ide u kontejner i izvrsava se tamo (izbegava kvarenje UTF-8 kroz PowerShell pipe).
    docker compose cp $sqlFile "db:$remote"
    docker compose exec -T -e PGCLIENTENCODING=UTF8 db psql @psql -f $remote
    $psqlExit = $LASTEXITCODE
    docker compose exec -T db rm -f $remote
    if ($psqlExit -ne 0) {
        Write-Host "SEED NIJE USPEO: psql je zavrsio sa kodom $psqlExit (vidi gresku iznad)."
        exit 1
    }
}

# 3) Stanje na kraju
Write-Host ''
Write-Host 'Porudzbine po statusu:'
docker compose exec -T db psql @psql -c "SELECT status, count(*) AS broj FROM orders GROUP BY status ORDER BY broj DESC"
docker compose exec -T db psql @psql -c "SELECT count(*) AS ukupno FROM orders"

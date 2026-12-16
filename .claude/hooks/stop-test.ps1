# Stop hook: kad Claude hoce da zavrsi, proveri backend testove.
# Ako testovi padaju, Claude ne sme da zavrsi (exit 2) i dobija poruku zasto.

# 1. Procitaj podatke koje Claude Code salje hook-u (u JSON formatu).
$ulaz = [Console]::In.ReadToEnd() | ConvertFrom-Json

# 2. Ako je hook vec jednom zaustavio Claude-a, pusti ga da zavrsi.
#    Bez ovoga bi Claude mogao da se vrti u krug.
if ($ulaz.stop_hook_active) { exit 0 }

# 3. Idi u root projekta.
Set-Location $env:CLAUDE_PROJECT_DIR

# 4. Ako u backend/ nema nekomitovanih izmena, nema sta da se testira.
$izmene = git status --porcelain -- backend
if (-not $izmene) { exit 0 }

# 5. Testovi traze Docker. Ako ne radi, samo upozori (ne blokira).
docker info *> $null
if ($LASTEXITCODE -ne 0) {
    [Console]::Error.WriteLine("Docker ne radi, pa backend testovi nisu pokrenuti.")
    exit 1
}

# 6. Pokreni testove i sacuvaj izlaz.
Set-Location backend
$izlaz = .\mvnw.cmd clean test 2>&1
if ($LASTEXITCODE -ne 0) {
    [Console]::Error.WriteLine("Backend testovi NE prolaze. Popravi pre nego sto kazes da je gotovo. Poslednje linije izlaza:")
    $izlaz | Select-Object -Last 40 | ForEach-Object { [Console]::Error.WriteLine($_) }
    exit 2
}

exit 0
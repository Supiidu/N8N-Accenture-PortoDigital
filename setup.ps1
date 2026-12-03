$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Write-Host "=== CityVision AI - Setup Automatizado v3 (Windows PowerShell) ===" -ForegroundColor Cyan

# Helper para gravar UTF-8 sem BOM (evita erros no Docker Compose e .env no PS 5.1)
function Write-Utf8NoBom {
    param(
        [string]$Path,
        [string]$Content
    )
    $fullPath = Join-Path (Get-Location).Path $Path
    $utf8NoBom = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText($fullPath, $Content, $utf8NoBom)
}

# Helper para adicionar Docker ao PATH da sessao atual se ja estiver instalado
function Add-DockerToPath {
    $dockerBin = Join-Path $env:ProgramFiles "Docker\Docker\resources\bin"
    if ((Test-Path $dockerBin) -and ($env:Path -notlike "*$dockerBin*")) {
        $env:Path = "$dockerBin;$env:Path"
    }
}

# 0. Verificar se estamos na pasta do repositorio
if (-not (Test-Path "workflows") -and (Test-Path "N8N-Accenture-PortoDigital\workflows")) {
    Write-Host "[INFO] Entrando na pasta N8N-Accenture-PortoDigital..." -ForegroundColor Yellow
    Set-Location "N8N-Accenture-PortoDigital"
}

if (-not (Test-Path "workflows")) {
    Write-Host "[AVISO] Pasta 'workflows' nao encontrada no diretorio atual ($((Get-Location).Path))." -ForegroundColor Yellow
    Write-Host "        Coloque este script dentro da pasta do repositorio N8N-Accenture-PortoDigital para importar os workflows e o banco." -ForegroundColor Yellow
}

# 1. Verificar ou instalar Docker Desktop
Add-DockerToPath
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host "[INFO] Docker nao encontrado. Tentando instalar o Docker Desktop automaticamente..." -ForegroundColor Yellow

    if (Get-Command winget -ErrorAction SilentlyContinue) {
        Write-Host "[INFO] Instalando via winget (pode pedir permissao de Administrador)..." -ForegroundColor Cyan
        winget install --id Docker.DockerDesktop -e --accept-source-agreements --accept-package-agreements
    } else {
        $installerUrl = "https://desktop.docker.com/win/main/amd64/Docker%20Desktop%20Installer.exe"
        $installerPath = Join-Path $env:TEMP "DockerDesktopInstaller.exe"
        Write-Host "[INFO] winget nao disponivel. Baixando instalador oficial do Docker Desktop..." -ForegroundColor Cyan
        Invoke-WebRequest -Uri $installerUrl -OutFile $installerPath -UseBasicParsing
        Write-Host "[INFO] Executando instalador (aceite o prompt de Administrador)..." -ForegroundColor Cyan
        Start-Process -FilePath $installerPath -ArgumentList "install", "--accept-license" -Verb RunAs -Wait
        Remove-Item $installerPath -Force -ErrorAction SilentlyContinue
    }

    Add-DockerToPath
    if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
        Write-Host ""
        Write-Host "[ACAO NECESSARIA] O Docker Desktop foi instalado, mas o Windows precisa reiniciar (ou abrir um novo terminal) para ativar o WSL 2 e o comando 'docker'." -ForegroundColor Yellow
        Write-Host "Reinicie o computador e rode este script novamente." -ForegroundColor Yellow
        exit 0
    }
}
Write-Host "[OK] Docker CLI encontrado." -ForegroundColor Green

# 1.1 Garantir que o daemon do Docker esta rodando
$dockerRunning = $false
try {
    docker info 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) { $dockerRunning = $true }
} catch {}

if (-not $dockerRunning) {
    $dockerExe = Join-Path $env:ProgramFiles "Docker\Docker\Docker Desktop.exe"
    if (Test-Path $dockerExe) {
        Write-Host "[INFO] Iniciando Docker Desktop em segundo plano..." -ForegroundColor Yellow
        Start-Process $dockerExe
    } else {
        Write-Error "Docker Desktop nao esta rodando e o executavel nao foi encontrado em '$dockerExe'. Abra o Docker Desktop manualmente e tente novamente."
    }

    Write-Host "[INFO] Aguardando o motor do Docker inicializar (ate 120s)..." -ForegroundColor Yellow
    $maxWait = 120
    $elapsed = 0
    while ($elapsed -lt $maxWait) {
        Start-Sleep -Seconds 4
        $elapsed += 4
        try {
            docker info 2>$null | Out-Null
            if ($LASTEXITCODE -eq 0) {
                $dockerRunning = $true
                break
            }
        } catch {}
    }

    if (-not $dockerRunning) {
        Write-Host ""
        Write-Host "[ACAO NECESSARIA] O Docker Desktop ainda nao ficou pronto." -ForegroundColor Yellow
        Write-Host "Se foi a primeira instalacao, aceite os termos na janela do Docker Desktop ou reinicie o Windows para concluir o WSL 2, e rode o script novamente." -ForegroundColor Yellow
        exit 1
    }
}
Write-Host "[OK] Docker Engine ativo." -ForegroundColor Green

# 2. Preparar .env.cityvision
$envFile = ".env.cityvision"
if (-not (Test-Path $envFile)) {
    if (Test-Path "infrastructure\postgres\.env.cityvision.example") {
        Copy-Item "infrastructure\postgres\.env.cityvision.example" $envFile
        Write-Host "[OK] Criado $envFile a partir do exemplo." -ForegroundColor Green
    } else {
        $defaultEnv = @'
POSTGRES_DB=cityvision
POSTGRES_USER=cityvision_migrator
POSTGRES_PASSWORD=cityvision_migrator_dev
CITYVISION_APP_USER=cityvision_app
CITYVISION_APP_PASSWORD=cityvision_app_dev
'@
        Write-Utf8NoBom -Path $envFile -Content $defaultEnv
        Write-Host "[OK] Criado $envFile padrao." -ForegroundColor Green
    }
}

# Carregar variaveis do .env.cityvision
$envVars = @{}
Get-Content $envFile | ForEach-Object {
    $line = $_.Trim()
    if ($line -and -not $line.StartsWith("#") -and $line.Contains("=")) {
        $parts = $line.Split("=", 2)
        $envVars[$parts[0].Trim()] = $parts[1].Trim()
    }
}
$pgUser  = $envVars["POSTGRES_USER"]
$pgDb    = $envVars["POSTGRES_DB"]
$appUser = if ($envVars.ContainsKey("CITYVISION_APP_USER")) { $envVars["CITYVISION_APP_USER"] } else { "cityvision_app" }
$appPass = if ($envVars.ContainsKey("CITYVISION_APP_PASSWORD")) { $envVars["CITYVISION_APP_PASSWORD"] } else { "cityvision_app_dev" }

if (-not $pgUser -or -not $pgDb) {
    Write-Error "POSTGRES_USER ou POSTGRES_DB nao encontrados em $envFile."
}

# 3. Criar docker-compose.yml se nao existir
if (-not (Test-Path "docker-compose.yml")) {
    $composeContent = @'
volumes:
  cityvision-pgdata:
  n8n-data:

services:
  postgres-cityvision:
    image: postgres:16-alpine
    container_name: n8n-postgres-cityvision-1
    restart: unless-stopped
    env_file:
      - .env.cityvision
    volumes:
      - cityvision-pgdata:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U $${POSTGRES_USER} -d $${POSTGRES_DB}"]
      interval: 5s
      timeout: 3s
      retries: 15

  n8n:
    image: n8nio/n8n:latest
    container_name: n8n-n8n-1
    restart: unless-stopped
    ports:
      - "127.0.0.1:5678:5678"
    environment:
      - N8N_HOST=127.0.0.1
      - N8N_PORT=5678
      - N8N_PROTOCOL=http
      - WEBHOOK_URL=http://127.0.0.1:5678/
      - GENERIC_TIMEZONE=America/Recife
    volumes:
      - n8n-data:/home/node/.n8n
      - ./workflows:/tmp/cityvision-workflows:ro
    depends_on:
      postgres-cityvision:
        condition: service_healthy
'@
    Write-Utf8NoBom -Path "docker-compose.yml" -Content $composeContent
    Write-Host "[OK] Gerado docker-compose.yml." -ForegroundColor Green
}

# 4. Subir containers
Write-Host "Subindo containers..."
docker compose up -d
if ($LASTEXITCODE -ne 0) { Write-Error "Falha ao subir containers com docker compose up -d." }

# 5. Aguardar PostgreSQL ficar pronto
Write-Host "Aguardando PostgreSQL..."
do {
    Start-Sleep -Seconds 2
    docker exec n8n-postgres-cityvision-1 pg_isready -U $pgUser -d $pgDb 2>$null | Out-Null
} while ($LASTEXITCODE -ne 0)
Write-Host "[OK] PostgreSQL pronto." -ForegroundColor Green

# 6. Criar role de aplicacao restrita (necessaria antes da migracao 003_knowledge_base.sql)
Write-Host "Garantindo role de aplicacao ($appUser)..."
$safeAppUser = $appUser.Replace("'", "''")
$safeAppPass = $appPass.Replace("'", "''")
$roleSql = @"
DO `$`$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = '$safeAppUser') THEN
    EXECUTE format('CREATE ROLE %I LOGIN PASSWORD %L', '$safeAppUser', '$safeAppPass');
  END IF;
END
`$`$;
"@
$roleSql | docker exec -i n8n-postgres-cityvision-1 psql -v ON_ERROR_STOP=1 -U $pgUser -d $pgDb
if ($LASTEXITCODE -ne 0) { Write-Error "Falha ao criar role $appUser." }
Write-Host "[OK] Role $appUser garantida." -ForegroundColor Green

# 7. Aplicar Migrations em ordem
if (Test-Path "database\migrations") {
    Get-ChildItem "database\migrations\*.sql" | Sort-Object Name | ForEach-Object {
        Write-Host "Aplicando migration: $($_.Name)"
        Get-Content $_.FullName -Raw | docker exec -i n8n-postgres-cityvision-1 psql -v ON_ERROR_STOP=1 -U $pgUser -d $pgDb
        if ($LASTEXITCODE -ne 0) { Write-Error "Falha ao aplicar migration $($_.Name)." }
    }
}

# 8. Conceder permissoes da role no schema cityvision
Write-Host "Aplicando permissoes da role $appUser no schema cityvision..."
$grantSql = @"
GRANT USAGE ON SCHEMA cityvision TO "$appUser";
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA cityvision TO "$appUser";
ALTER DEFAULT PRIVILEGES IN SCHEMA cityvision GRANT SELECT, INSERT, UPDATE ON TABLES TO "$appUser";
"@
$grantSql | docker exec -i n8n-postgres-cityvision-1 psql -v ON_ERROR_STOP=1 -U $pgUser -d $pgDb
if ($LASTEXITCODE -ne 0) { Write-Error "Falha ao conceder permissoes para $appUser." }
Write-Host "[OK] Permissoes aplicadas." -ForegroundColor Green

# 9. Aplicar Seeds em ordem
if (Test-Path "database\seeds") {
    Get-ChildItem "database\seeds\*.sql" | Sort-Object Name | ForEach-Object {
        Write-Host "Aplicando seed: $($_.Name)"
        Get-Content $_.FullName -Raw | docker exec -i n8n-postgres-cityvision-1 psql -v ON_ERROR_STOP=1 -U $pgUser -d $pgDb
        if ($LASTEXITCODE -ne 0) { Write-Error "Falha ao aplicar seed $($_.Name)." }
    }
}

# 10. Importar Workflows no n8n
if (Test-Path "workflows") {
    Write-Host "Aguardando n8n inicializar para importar workflows..."
    Start-Sleep -Seconds 5
    try {
        docker exec n8n-n8n-1 n8n import:workflow --separate --input=/tmp/cityvision-workflows
    } catch {
        Write-Host "[AVISO] Importacao CLI retornou aviso; confira os workflows em http://127.0.0.1:5678." -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "=== Setup concluido! ===" -ForegroundColor Green
Write-Host "1. Acesse o n8n em: http://127.0.0.1:5678"
Write-Host "2. Configure a credencial NVIDIA NIM (Base URL: https://integrate.api.nvidia.com/v1, Responses API desativada)."
Write-Host "3. Configure a credencial Postgres (Host: postgres-cityvision, Porta: 5432, DB: $pgDb, Usuario: $appUser)."
Write-Host "4. Ative os workflows 02 a 08 antes de testar o 01 (Orquestrador)."

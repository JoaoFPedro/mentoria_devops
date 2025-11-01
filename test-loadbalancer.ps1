# Script de teste para verificar o funcionamento do load balancer

Write-Host "🔍 Testando Load Balancer..." -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan

# Fazer 10 requisições e verificar as respostas
Write-Host "`n📈 Fazendo 10 requisições ao load balancer:" -ForegroundColor Yellow
for ($i = 1; $i -le 10; $i++) {
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:8080" -UseBasicParsing
        $serverMatch = [regex]::Match($response.Content, "Server \d")
        if ($serverMatch.Success) {
            Write-Host "Requisição ${i}: $($serverMatch.Value)" -ForegroundColor Green
        } else {
            Write-Host "Requisição ${i}: Resposta inesperada" -ForegroundColor Red
        }
    } catch {
        Write-Host "Requisição ${i}: Erro - $($_.Exception.Message)" -ForegroundColor Red
    }
    Start-Sleep -Seconds 1
}

Write-Host "`n🏥 Verificando Health Check:" -ForegroundColor Yellow
try {
    $health = Invoke-WebRequest -Uri "http://localhost:8080/health" -UseBasicParsing
    Write-Host $health.Content -ForegroundColor Green
} catch {
    Write-Host "Health check falhou: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n📊 Status do Nginx:" -ForegroundColor Yellow
try {
    $status = Invoke-WebRequest -Uri "http://localhost:8080/status" -UseBasicParsing
    Write-Host $status.Content -ForegroundColor Green
} catch {
    Write-Host "Status check falhou: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n🌐 Testando acesso direto aos servidores:" -ForegroundColor Yellow
$servers = @(
    @{ Name="Server 1"; Port=8081 },
    @{ Name="Server 2"; Port=8082 },
    @{ Name="Server 3"; Port=8083 }
)

foreach ($server in $servers) {
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:$($server.Port)" -UseBasicParsing
        $serverMatch = [regex]::Match($response.Content, "Server \d")
        if ($serverMatch.Success) {
            Write-Host "$($server.Name): ✅ Online" -ForegroundColor Green
        } else {
            Write-Host "$($server.Name): ⚠️  Resposta inesperada" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "$($server.Name): ❌ Offline" -ForegroundColor Red
    }
}

Write-Host "`n🔗 Testando endpoints do Reverse Proxy:" -ForegroundColor Yellow
$proxyEndpoints = @(
    @{ Name="Health Check"; Path="/health" },
    @{ Name="Nginx Status"; Path="/status" },
    @{ Name="System Info"; Path="/api/system" },
    @{ Name="Metrics"; Path="/api/metrics" },
    @{ Name="API Ping"; Path="/api/ping" },
    @{ Name="API Version"; Path="/api/version" },
    @{ Name="Config Info"; Path="/api/config" },
    @{ Name="Simple Ping"; Path="/ping" }
)

foreach ($endpoint in $proxyEndpoints) {
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:8080$($endpoint.Path)" -UseBasicParsing
        if ($response.StatusCode -eq 200) {
            Write-Host "  $($endpoint.Name): ✅ OK (Status: $($response.StatusCode))" -ForegroundColor Green
        } else {
            Write-Host "  $($endpoint.Name): ⚠️  Status: $($response.StatusCode)" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "  $($endpoint.Name): ❌ Erro" -ForegroundColor Red
    }
}

Write-Host "`n🔗 Testando endpoints dos Web Servers:" -ForegroundColor Yellow
$serverEndpoints = @(
    @{ Name="Web Server Health"; Path="/api/health" },
    @{ Name="Web Server Info"; Path="/api/info" },
    @{ Name="Web Server Stats"; Path="/api/stats" },
    @{ Name="About Page"; Path="/about" }
)

foreach ($endpoint in $serverEndpoints) {
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:8080$($endpoint.Path)" -UseBasicParsing
        if ($response.StatusCode -eq 200) {
            Write-Host "  $($endpoint.Name): ✅ OK (Status: $($response.StatusCode))" -ForegroundColor Green
        } else {
            Write-Host "  $($endpoint.Name): ⚠️  Status: $($response.StatusCode)" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "  $($endpoint.Name): ❌ Erro" -ForegroundColor Red
    }
}

Write-Host "`n📋 Resumo dos Endpoints Disponíveis:" -ForegroundColor Cyan
Write-Host "`n🔄 Endpoints do Reverse Proxy:" -ForegroundColor White
Write-Host "  🏠 http://localhost:8080/             - Página principal (load balanced)" -ForegroundColor Gray
Write-Host "  💚 http://localhost:8080/health       - Health check do proxy" -ForegroundColor Gray
Write-Host "  📊 http://localhost:8080/status       - Status detalhado do Nginx" -ForegroundColor Gray
Write-Host "  🖥️  http://localhost:8080/api/system   - Info do sistema (JSON)" -ForegroundColor Gray
Write-Host "  � http://localhost:8080/api/metrics  - Métricas do load balancer (JSON)" -ForegroundColor Gray
Write-Host "  🏓 http://localhost:8080/api/ping     - Ping avançado (JSON)" -ForegroundColor Gray
Write-Host "  📦 http://localhost:8080/api/version  - Versão da API (JSON)" -ForegroundColor Gray
Write-Host "  ⚙️  http://localhost:8080/api/config   - Configuração do LB (JSON)" -ForegroundColor Gray
Write-Host "  🏓 http://localhost:8080/ping         - Ping simples (text)" -ForegroundColor Gray

Write-Host "`n🌐 Endpoints dos Web Servers (via Load Balancer):" -ForegroundColor White
Write-Host "  💚 http://localhost:8080/api/health   - Health check dos servidores (JSON)" -ForegroundColor Gray
Write-Host "  ℹ️  http://localhost:8080/api/info     - Info dos servidores (JSON)" -ForegroundColor Gray
Write-Host "  📊 http://localhost:8080/api/stats    - Estatísticas dos servidores (JSON)" -ForegroundColor Gray
Write-Host "  📋 http://localhost:8080/about        - Página sobre o servidor" -ForegroundColor Gray

Write-Host "`n✅ Teste concluído!" -ForegroundColor Cyan
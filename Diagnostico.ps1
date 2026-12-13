
# ==========================================
# PROJETO: DIAGNOSTICO WINDOWS 2.0
# AUTOR: Bruno
# OBJETIVO: Inventario e diagnostico de hardware
# ==========================================

Clear-Host

Write-Host "========================================"
Write-Host "       DIAGNOSTICO WINDOWS 2.0"
Write-Host "========================================"

$Relatorio = @()

# 1. SISTEMA
$Sistema = Get-CimInstance Win32_OperatingSystem
$Computador = Get-CimInstance Win32_ComputerSystem
$Processador = Get-CimInstance Win32_Processor

$Relatorio += "========== SISTEMA =========="
$Relatorio += "Computador: $($Computador.Name)"
$Relatorio += "Fabricante: $($Computador.Manufacturer)"
$Relatorio += "Modelo: $($Computador.Model)"
$Relatorio += "Windows: $($Sistema.Caption)"
$Relatorio += "Versao: $($Sistema.Version)"
$Relatorio += "Processador: $($Processador.Name)"
$Relatorio += ""

# 2. MEMORIA RAM
$Memorias = Get-CimInstance Win32_PhysicalMemory

$Relatorio += "========== MEMORIA RAM =========="

foreach ($Memoria in $Memorias) {
    $Capacidade = [math]::Round($Memoria.Capacity / 1GB, 2)

    $Relatorio += "Modulo: $Capacidade GB"
    $Relatorio += "Fabricante: $($Memoria.Manufacturer)"
    $Relatorio += "Velocidade: $($Memoria.Speed) MHz"
    $Relatorio += "--------------------------------"
}

$Relatorio += "Total instalado: $([math]::Round($Computador.TotalPhysicalMemory / 1GB, 2)) GB"
$Relatorio += ""

# 3. PLACA DE VIDEO
$GPUs = Get-CimInstance Win32_VideoController

$Relatorio += "========== PLACA DE VIDEO =========="

foreach ($GPU in $GPUs) {
    $Relatorio += "Nome: $($GPU.Name)"
    $Relatorio += "Driver: $($GPU.DriverVersion)"

if ($GPU.AdapterRAM) {
    $VRAM = [math]::Round($GPU.AdapterRAM / 1GB, 2)
    
    $Relatorio += "Memoria reportada pelo Windows (WMI): $VRAM GB"
    $Relatorio += "Observacao: Esse campo pode apresentar valores limitados."
}

    $Relatorio += "--------------------------------"
}

$Relatorio += ""

# 4. DISCOS FISICOS
$Relatorio += "========== DISCOS FISICOS =========="

try {
    $DiscosFisicos = Get-PhysicalDisk -ErrorAction Stop

    foreach ($Disco in $DiscosFisicos) {
        $Tamanho = [math]::Round($Disco.Size / 1GB, 2)

        $Relatorio += "Modelo: $($Disco.FriendlyName)"
        $Relatorio += "Fabricante: $($Disco.Manufacturer)"
        $Relatorio += "Tipo: $($Disco.MediaType)"
        $Relatorio += "Tamanho: $Tamanho GB"
        $Relatorio += "Saude: $($Disco.HealthStatus)"
        $Relatorio += "--------------------------------"
    }
}
catch {
    $Relatorio += "Nao foi possivel consultar os discos fisicos."
}

$Relatorio += ""

# 5. UNIDADES DE ARMAZENAMENTO
$Relatorio += "========== UNIDADES =========="

$Unidades = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3"

foreach ($Unidade in $Unidades) {
    $Total = [math]::Round($Unidade.Size / 1GB, 2)
    $Livre = [math]::Round($Unidade.FreeSpace / 1GB, 2)

    $Relatorio += "$($Unidade.DeviceID)"
    $Relatorio += "Total: $Total GB"
    $Relatorio += "Livre: $Livre GB"
    $Relatorio += "--------------------------------"
}

$Relatorio += ""

# 6. REDE
$Relatorio += "========== REDE =========="

$Adaptadores = Get-NetIPConfiguration

foreach ($Adaptador in $Adaptadores) {
    if ($Adaptador.IPv4Address) {
        $Relatorio += "Adaptador: $($Adaptador.InterfaceAlias)"
        $Relatorio += "IPv4: $($Adaptador.IPv4Address.IPAddress)"
        $Relatorio += "Gateway: $($Adaptador.IPv4DefaultGateway.NextHop)"
        $Relatorio += "DNS: $($Adaptador.DNSServer.ServerAddresses -join ', ')"
        $Relatorio += "--------------------------------"
    }
}

# 7. GERAR RELATORIO
$Desktop = [Environment]::GetFolderPath("Desktop")
$Arquivo = Join-Path $Desktop "Relatorio_Diagnostico.txt"

$Relatorio | Out-File -FilePath $Arquivo -Encoding utf8

# EXIBIR RESULTADO
Write-Host ""
$Relatorio | ForEach-Object {
    Write-Host $_
}

Write-Host ""
Write-Host "========================================"
Write-Host "DIAGNOSTICO FINALIZADO!"
Write-Host "Relatorio salvo na area de trabalho."
Write-Host "========================================" -ForegroundColor Green


# ==========================================
# Projeto: Diagnostico Windows
# Autor: BrunoV
# Objetivo: Coleta de informacoes do computador
# ==========================================

Clear-Host

Write-Host "====================================="
Write-Host "       DIAGNOSTICO DO WINDOWS"
Write-Host "====================================="

# Informacoes do sistema
$Sistema = Get-CimInstance Win32_OperatingSystem
$Computador = Get-CimInstance Win32_ComputerSystem
$Processador = Get-CimInstance Win32_Processor
$Memoria = Get-CimInstance Win32_PhysicalMemory
$Discos = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3"

# Informacoes de rede
$Rede = Get-NetIPConfiguration |
    Where-Object { $_.IPv4Address -ne $null }

# Montagem do relatorio
$Relatorio = @()

$Relatorio += "DIAGNOSTICO DO COMPUTADOR"
$Relatorio += "Data: $(Get-Date)"
$Relatorio += "-------------------------------------"
$Relatorio += "Computador: $($Computador.Name)"
$Relatorio += "Fabricante: $($Computador.Manufacturer)"
$Relatorio += "Modelo: $($Computador.Model)"
$Relatorio += "Windows: $($Sistema.Caption)"
$Relatorio += "Versao: $($Sistema.Version)"
$Relatorio += "Processador: $($Processador.Name)"
$Relatorio += "Memoria RAM: $([math]::Round($Computador.TotalPhysicalMemory / 1GB, 2)) GB"

$Relatorio += ""
$Relatorio += "INFORMACOES DOS DISCOS"

foreach ($Disco in $Discos) {
    $Total = [math]::Round($Disco.Size / 1GB, 2)
    $Livre = [math]::Round($Disco.FreeSpace / 1GB, 2)

    $Relatorio += "$($Disco.DeviceID) - Total: $Total GB | Livre: $Livre GB"
}

$Relatorio += ""
$Relatorio += "INFORMACOES DE REDE"

foreach ($Interface in $Rede) {
    $Relatorio += "Adaptador: $($Interface.InterfaceAlias)"
    $Relatorio += "IPv4: $($Interface.IPv4Address.IPAddress)"
}

# Exibir na tela
$Relatorio | ForEach-Object {
    Write-Host $_
}

# Salvar arquivo na area de trabalho
$Desktop = [Environment]::GetFolderPath("Desktop")
$Arquivo = Join-Path $Desktop "Relatorio_Diagnostico.txt"

$Relatorio | Out-File -FilePath $Arquivo -Encoding utf8

Write-Host ""
Write-Host "Relatorio salvo em: $Arquivo" -ForegroundColor Green

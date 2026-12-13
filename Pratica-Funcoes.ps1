
# Pratica de funcoes PowerShell

function Mostrar-Computador {
    $Computador = Get-CimInstance Win32_ComputerSystem

    Write-Host "Nome do computador: $($Computador.Name)"
    Write-Host "Fabricante: $($Computador.Manufacturer)"
    Write-Host "Modelo: $($Computador.Model)"
}

function Mostrar-Processador {
    $Processador = Get-CimInstance Win32_Processor

    Write-Host "Processador: $($Processador.Name)"
}

function Mostrar-Memoria {
    $Computador = Get-CimInstance Win32_ComputerSystem

    $RAM = [math]::Round(
        $Computador.TotalPhysicalMemory / 1GB, 2
    )

    Write-Host "Memoria RAM: $RAM GB"
}

# EXECUCAO DAS FUNCOES

Clear-Host

Write-Host "===== DIAGNOSTICO SIMPLIFICADO ====="

Mostrar-Computador

Write-Host ""

Mostrar-Processador

Write-Host ""

Mostrar-Memoria

Write-Host ""
Write-Host "Diagnostico concluido!"

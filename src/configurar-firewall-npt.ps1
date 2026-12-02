#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Crea una regla de entrada en el Firewall de Windows para el puerto 123 UDP.

.DESCRIPTION
    Configura una regla de firewall de entrada llamada "NPT server" que permite
    el tráfico UDP en el puerto local 123 (puerto usado por NTP).
    Si la regla ya existe, se elimina y se vuelve a crear para dejarla en un
    estado conocido.

.EXAMPLE
    .\configurar-firewall-npt.ps1
#>

$NombreRegla = "NPT server"
$Puerto      = 123
$Protocolo   = "UDP"

try {
    $existente = Get-NetFirewallRule -DisplayName $NombreRegla -ErrorAction SilentlyContinue
    if ($existente) {
        Write-Host "La regla '$NombreRegla' ya existe. Se reemplazará..." -ForegroundColor Yellow
        $existente | Remove-NetFirewallRule
    }

    New-NetFirewallRule `
        -DisplayName $NombreRegla `
        -Description "Permite tráfico de entrada UDP en el puerto $Puerto" `
        -Direction Inbound `
        -Protocol $Protocolo `
        -LocalPort $Puerto `
        -Action Allow `
        -Profile Any `
        -Enabled True | Out-Null

    Write-Host "Regla '$NombreRegla' creada correctamente (entrada, $Protocolo/$Puerto)." -ForegroundColor Green
    Get-NetFirewallRule -DisplayName $NombreRegla |
        Get-NetFirewallPortFilter |
        Format-Table Protocol, LocalPort -AutoSize
}
catch {
    Write-Error "No se pudo crear la regla: $_"
    exit 1
}

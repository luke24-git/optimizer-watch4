$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
& $adb start-server | Out-Null

function Trova($servizio) {
    foreach ($tentativo in 1..10) {
        $riga = & $adb mdns services | Select-String $servizio | Select-Object -First 1
        if ($riga -and $riga.Line -match '(\d+\.\d+\.\d+\.\d+:\d+)') { return $Matches[1] }
        Start-Sleep -Seconds 1
    }
}

function Collega {
    $indirizzo = Trova '_adb-tls-connect'
    if ($indirizzo -and ((& $adb connect $indirizzo) -match 'connected to')) {
        $env:ANDROID_SERIAL = $indirizzo
        Write-Host "Collegato a $indirizzo"
        return $true
    }
    return $false
}

if (Collega) { return }

# Prima volta su questo PC: serve l'associazione
Write-Host "Sull'orologio, in Debug wireless, tocca 'Associa nuovo dispositivo'."
$codice = Read-Host "Codice mostrato sull'orologio (Invio per annullare)"
if ($codice) {
    $associa = Trova '_adb-tls-pairing'
    if (!$associa) { $associa = Read-Host "IP:PORTA mostrati insieme al codice" }
    & $adb pair $associa $codice
    if (Collega) { return }
}
Write-Host "Orologio non trovato: controlla Debug wireless e Wi-Fi."

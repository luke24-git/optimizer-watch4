# Disinstalla le app inutili dal Galaxy Watch 4 (utente 0, senza root).
#   .\ottimizza.ps1               disinstalla
#   .\ottimizza.ps1 -Ripristina   rimette tutto
param([switch]$Ripristina)

# Da tenere: impostazioni, Health e Health Monitor, Play Store, telefono, rubrica, Wallet, SmartThings
$tieni = 'settings|health|com\.android\.vending|dialer|phone|telecom|contact|wallet|oneconnect|smartthings'
# Di sistema: senza queste l'orologio puo' non funzionare
$vitali = '^android$|com\.google\.android\.gms|gsf|systemui|sysui|launcher|home|watchface|honeyboard|inputmethod|bluetooth|nfc|wssync|soagent|fota|setupwizard|safety|permission|packageinstaller|webview'
# Senza icona ma da togliere comunque
$extra = @(
    'com.samsung.android.wear.calculator'
    'com.samsung.android.wear.voicerecorder'
    'com.samsung.android.watch.budscontroller'
    'com.samsung.android.bixby.agent'
    'com.samsung.android.bixby.wakeup'
    'com.samsung.android.samsungpay.gear'
    'com.google.android.wearable.assistant'
)
# Servizi in background da disattivare
$servizi = @(
    'com.samsung.android.watch.runestone.app'            # personalizzazione Samsung
    'com.samsung.android.wear.smartswitchassistant'      # trasferimento dati
    'com.sec.android.easyMover'                          # trasferimento dati
    'com.sec.android.diagmonagent'                       # invio diagnostica
    'com.samsung.android.dqagent'                        # raccolta dati qualita'
    'com.samsung.android.watch.selfdiagnostics'
    'com.google.android.apps.wearable.retailattractloop' # demo da negozio
    'com.samsung.android.app.routines'                   # routine
    'com.sds.emm.cloud.knox.samsung'                     # gestione aziendale
    'com.sec.android.app.samsungapps'                    # Galaxy Store
    'com.samsung.android.mediacontroller'                # controlli multimediali
)
$elenco = "$PSScriptRoot\rimosse.txt"

$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
& "$PSScriptRoot\connetti.ps1"
if ((& $adb get-state) -ne 'device') { Write-Host "Orologio non collegato."; return }

function Installate { (& $adb shell pm list packages --user 0) | ForEach-Object { $_.Trim() } }

$prima = Installate

if ($Ripristina) {
    $extra += $servizi
    if (!(Test-Path $elenco)) { $app = $extra + 'com.google.android.apps.maps' + 'com.samsung.android.wearable.music' }
    else { $app = @(Get-Content $elenco) + $extra + 'com.google.android.apps.maps' + 'com.samsung.android.wearable.music' }
    foreach ($p in ($app | Sort-Object -Unique)) {
        & $adb shell cmd package install-existing --user 0 $p | Out-Null
        & $adb shell pm enable --user 0 $p | Out-Null
        if ((Installate) -contains "package:$p") { Write-Host "Ripristinata:   $p" }
        else { Write-Host "NON ripristinata: $p" }
    }
    return
}

foreach ($p in $servizi) {
    if ($prima -notcontains "package:$p") { continue }
    & $adb shell am force-stop $p
    & $adb shell pm disable-user --user 0 $p | Out-Null
    $spente = (& $adb shell pm list packages -d --user 0) | ForEach-Object { $_.Trim() }
    if ($spente -contains "package:$p") { Write-Host "Disattivato:    $p" }
    else { Write-Host "NON disattivato: $p" }
}
$prima = Installate
$spente = (& $adb shell pm list packages -d --user 0) | ForEach-Object { $_.Trim() }
$prima = $prima | Where-Object { $spente -notcontains $_ }

# App con un'icona nel menu
$icone = (& $adb shell cmd package query-activities --brief -a android.intent.action.MAIN -c android.intent.category.LAUNCHER) |
    ForEach-Object { if ($_ -match '^\s*([\w\.]+)/') { $Matches[1] } }
if (!$icone) { Write-Host "Non riesco a leggere l'elenco delle app: non tolgo niente."; return }

# App installate (solo da mostrare): protette restano le it.luca.*
$tue = (& $adb shell pm list packages -3 --user 0) | ForEach-Object { $_.Trim() -replace '^package:', '' }

$app = @($icone + $extra | Sort-Object -Unique | Where-Object {
    $prima -contains "package:$_" -and $_ -notmatch $tieni -and $_ -notmatch $vitali -and $_ -notlike 'it.luca.*'
})

Write-Host "`nNon di fabbrica (info):"; $tue
Write-Host "`nRestano (con icona):"; $icone | Where-Object { $app -notcontains $_ } | Sort-Object -Unique
if (!$app) { Write-Host "`nNiente da togliere."; return }
Write-Host "`nDa TOGLIERE:"; $app
if ((Read-Host "`nScrivi SI per continuare") -ne 'SI') { return }
$app | Add-Content $elenco

foreach ($p in $app) {
    & $adb shell am force-stop $p
    & $adb shell pm uninstall --user 0 $p | Out-Null

    if ((Installate) -notcontains "package:$p") { Write-Host "Disinstallata:  $p"; continue }

    # Se la disinstallazione e' rifiutata, almeno la disattiva
    & $adb shell pm disable-user --user 0 $p | Out-Null
    $spente = (& $adb shell pm list packages -d --user 0) | ForEach-Object { $_.Trim() }
    if ($spente -contains "package:$p") { Write-Host "Solo disattivata: $p" }
    else { Write-Host "NON RIMOSSA:    $p" }
}

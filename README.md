# Disattivare e rimuovere app dal Galaxy Watch 4

Senza root, da un PC Windows. Tutto si può annullare.

## 1. Preparare il PC
```powershell
winget install --id Git.Git -e
winget install --id Google.AndroidStudio -e
```
Aprire Android Studio e completare la configurazione iniziale (in SDK Manager: Platform-Tools).
Poi, in PowerShell:
```powershell
git clone https://github.com/luke24-git/optimizer-watch4.git
cd optimizer-watch4
```

## 2. Preparare l'orologio
1. Impostazioni > Info orologio > Informazioni software: toccare 7 volte "Versione software".
2. Opzioni sviluppatore: attivare Debug ADB e Debug wireless.
3. PC e orologio sulla stessa rete Wi-Fi.

## 3. Collegarsi
```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force
.\connetti.ps1
$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
```
La prima volta lo script chiede il codice di associazione (sull'orologio: Debug wireless >
Associa nuovo dispositivo).

## 4. Trovare l'app
```powershell
& $adb shell pm list packages                              # tutte
& $adb shell pm list packages -3                           # installate da te
& $adb shell pm list packages | Select-String "weather"    # cerca per parola
```

## 5. Disattivare (consigliato)
```powershell
& $adb shell pm disable-user --user 0 nome.del.pacchetto
& $adb shell pm enable nome.del.pacchetto                  # riattiva
& $adb shell pm list packages -d                           # elenco disattivate
```

## 6. Rimuovere
```powershell
& $adb shell pm uninstall --user 0 nome.del.pacchetto
& $adb shell cmd package install-existing nome.del.pacchetto   # ripristina un'app di sistema
```
I dati dell'app vanno persi. Un'app installata da te si recupera solo dal Play Store.

## Esempi
| App | Pacchetto |
|---|---|
| Bixby | `com.samsung.android.bixby.agent`, `com.samsung.android.bixby.wakeup` |
| Samsung Pay | `com.samsung.android.samsungpay.gear` |
| Assistente Google | `com.google.android.wearable.assistant` |
| Mappe | `com.google.android.apps.maps` |
| Musica Samsung | `com.samsung.android.wearable.music` |

## Da non toccare
Google Play Services (`com.google.android.gms`), interfaccia di sistema (`sysui`, `systemui`),
impostazioni, NFC, Bluetooth, tastiera (`honeyboard`), aggiornamenti (`wssyncmldm`, `soagent`,
`setupwizard.fota`) e `safety_assistance` (SOS e rilevamento cadute).

## Finito
Spegnere Debug ADB e Debug wireless sull'orologio.

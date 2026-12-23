# FAPPS — Central de Atualização de Aplicativos

Hub multiplataforma desenvolvido em **Flutter** para gerenciar, instalar, atualizar e fazer rollback/downgrade dos seus próprios aplicativos em **Windows (PC)**, **Android (celular e tablet)** e **Android TV**.

---

## 1. Identidade Visual (Kit da Marca)

O tema centralizado fica em `lib/core/theme/` e aplica integralmente o Kit da Marca FAPPS:

| Token | Hex | Uso |
| :--- | :--- | :--- |
| `pureWhite` | `#FFFFFF` | Wordmark, títulos principais, botão **Abrir** e alto contraste |
| `deepBlack` | `#0A0A0A` | Fundo principal e splash nativo (sem flash branco) |
| `darkCharcoal` | `#141414` | Cartões, superfícies, painéis e modais |
| `sophisticatedRed` | `#E50914` | Accent primário, foco D-Pad na TV, badges de atualização e CTAs |

**Tipografia empacotada localmente (`assets/fonts/`):**
- **Barlow Condensed** (`600`/`700`/`800`): wordmark `FAPPS`, títulos display e KPIs.
- **Inter** (`400`/`500`/`600`/`700`): títulos de interface, nomes de apps, botões e changelogs.
- **JetBrains Mono** (`400`/`500`/`600`): versões, hashes SHA-256, velocidade de download e URLs.

---

## 2. Arquitetura do Projeto

```text
lib/
├── core/
│   ├── constants/          # Constantes globais, chaves SharedPreferences e canal nativo
│   ├── theme/              # Tokens, tipografia e ThemeData oficial da marca FAPPS
│   └── utils/              # Formatadores (bytes, MB/s, ETA, datas pt-BR, SHA-256)
├── domain/
│   ├── models/             # DevicePlatform, AppManifest, ManagedApp, InstalledAppInfo, DownloadTask
│   └── services/           # Comparação SemVer + versionCode e detecção de downgrade
├── data/
│   ├── platform/           # AndroidPlatformBridge (MethodChannel), WindowsPlatformBridge (Registry/ZIP/EXE/MSI)
│   ├── repositories/       # SettingsRepository (SharedPreferences) e ManifestRepository (HTTP + cache + demo)
│   └── services/           # DownloadService (streaming, progresso, velocidade, ETA e SHA-256 em chunks)
└── presentation/
    ├── state/              # HubController (ChangeNotifier)
    ├── widgets/            # FappsBrand, FappsFocusable (D-Pad), AppActionButton, banners e diálogos
    └── screens/            # Splash, HubShell, DesktopTvHubView, MobileHubView, AppDetailPanel, VersionHistoryList, SettingsScreen
```

---

## 3. Formato e Hospedagem do `manifest.json`

O arquivo de modelo completo está em [`manifest.json`](manifest.json) (e também embutido em `assets/demo/manifest.json` para testes offline).

Ele inclui:
- **`fapps-hub`** (`isSelf: true`, `1.1.0` > `1.0.0+100` embutido): demonstra a **auto-atualização da própria Central**.
- **`cinestream-pro`**: 3 versões (`3.2.0`, `3.1.4`, `3.0.0`) para `windows`, `android` e `android_tv`.
- **`syncvault`**: 3 versões (`2.4.1`, `2.3.0`, `2.1.5`) para `windows` e `android` (sem `android_tv`, demonstrando o filtro automático por plataforma).

Você pode hospedar o `manifest.json` e os binários em:
- **GitHub Releases** (`https://raw.githubusercontent.com/<user>/<repo>/main/manifest.json`)
- **Cloudflare R2** (bucket público ou domínio próprio com CDN)
- **Servidor HTTP/HTTPS próprio**

Para gerar o hash **SHA-256** de cada instalador antes de publicar no manifesto:

- **Linux / macOS:**
  ```bash
  sha256sum seu-app-1.0.0.apk
  sha256sum seu-app-1.0.0-setup.exe
  ```
- **Windows (PowerShell):**
  ```powershell
  Get-FileHash .\seu-app-1.0.0-setup.exe -Algorithm SHA256
  ```

> **Dica:** Para testar com um servidor local HTTP sem HTTPS no Android durante o desenvolvimento, altere `android:usesCleartextTraffic="true"` em `android/app/src/main/AndroidManifest.xml` (mantenha `false` em produção).

---

## 4. Permissões Nativas do Android e Android TV

Já configuradas em `android/app/src/main/AndroidManifest.xml` e `android/app/src/main/res/xml/file_paths.xml`:

| Configuração | Finalidade |
| :--- | :--- |
| `android.permission.INTERNET` | Baixar o `manifest.json` remoto e os instaladores `.apk` |
| `android.permission.REQUEST_INSTALL_PACKAGES` | Abrir o instalador nativo do Android (o app verifica `canRequestPackageInstalls()` e leva o usuário às configurações caso necessário) |
| `android.permission.REQUEST_DELETE_PACKAGES` | Solicitar desinstalação antes de um downgrade no Android |
| `android.permission.QUERY_ALL_PACKAGES` | Consultar via `PackageManager` se cada app listado está instalado e ler `versionName`/`versionCode` |
| `android.software.leanback` (`required="false"`) | Permite instalar o **mesmo APK** em celulares, tablets e Android TV |
| `android.hardware.touchscreen` (`required="false"`) | Necessário para o app aparecer na loja/launcher de Android TV sem tela sensível ao toque |
| `LEANBACK_LAUNCHER` + `android:banner="@drawable/tv_banner"` | Exibe o banner 16:9 oficial FAPPS na tela inicial do Android TV |
| `androidx.core.content.FileProvider` | Compartilha o `.apk` salvo em `cache/fapps_downloads/` com o instalador via URI segura (`content://`) |

> **Nota sobre Google Play:** `QUERY_ALL_PACKAGES` e `REQUEST_INSTALL_PACKAGES` têm restrições rígidas na Play Store. Como a FAPPS é uma central pessoal/sideload distribuída fora da loja, o uso é padrão e direto.

### Detecção no Windows
A `WindowsPlatformBridge` verifica a versão instalada nesta ordem:
1. Chave própria no Registro: `HKCU\SOFTWARE\FAPPS\Apps\<id>` (e `HKLM`)
2. Chaves padrão de desinstalação do Windows (`Uninstall`) em `HKLM`, `WOW6432Node` e `HKCU`
3. Arquivo `version.json` no diretório `windowsInstallDir`
4. Registro JSON local em `%APPDATA%` (`installed_apps.json`)

---

## 5. Como Gerar os Builds Finais

Pré-requisitos: Flutter SDK 3.x (estável), Android SDK 36 (para `.apk`) e Visual Studio com workload *Desktop development with C++* em uma máquina Windows (para `.exe`).

### Instalar dependências
```bash
flutter pub get
```

### Android e Android TV (`.apk` universal)
1. Gere uma chave de assinatura (keystore) se ainda não tiver uma:
   ```bash
   keytool -genkey -v -keystore ~/fapps-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias fapps
   ```
2. Configure `signingConfigs.release` em `android/app/build.gradle.kts` usando `android/key.properties` (nunca versione a senha).
3. Compile o APK de release:
   ```bash
   # APK universal (funciona em celular, tablet e Android TV ARM/ARM64/x64)
   flutter build apk --release

   # Ou APKs menores divididos por arquitetura
   flutter build apk --release --split-per-abi
   ```
   Saída: `build/app/outputs/flutter-apk/app-release.apk`

### Windows (`.exe`)
Execute em um PC com Windows:
```powershell
flutter build windows --release
```
Saída: `build\windows\x64\runner\Release\fapps.exe` (mantenha junto com todas as DLLs e a pasta `data\` gerada no mesmo diretório).

Para gerar um **instalador único `fapps-setup.exe`** (compatível com instalação silenciosa `/VERYSILENT /NORESTART`), use o **Inno Setup**:
```iss
[Setup]
AppName=FAPPS
AppVersion=1.0.0
DefaultDirName={localappdata}\Programs\FAPPS
OutputBaseFilename=fapps-hub-1.0.0-windows-setup
Compression=lzma2
SolidCompression=yes
SetupIconFile=windows\runner\resources\app_icon.ico

[Files]
Source: "build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\FAPPS"; Filename: "{app}\fapps.exe"

[Registry]
Root: HKCU; Subkey: "SOFTWARE\FAPPS\Apps\fapps-hub"; ValueType: string; ValueName: "DisplayVersion"; ValueData: "1.0.0"; Flags: uninsdeletekey
Root: HKCU; Subkey: "SOFTWARE\FAPPS\Apps\fapps-hub"; ValueType: dword; ValueName: "VersionCode"; ValueData: 100
Root: HKCU; Subkey: "SOFTWARE\FAPPS\Apps\fapps-hub"; ValueType: string; ValueName: "InstallLocation"; ValueData: "{app}"
Root: HKCU; Subkey: "SOFTWARE\FAPPS\Apps\fapps-hub"; ValueType: string; ValueName: "ExecutablePath"; ValueData: "{app}\fapps.exe"
```

---

## 6. Testes e Qualidade

```bash
flutter analyze
flutter test
```

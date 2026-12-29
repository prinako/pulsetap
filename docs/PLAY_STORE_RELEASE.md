# Google Play Store Release Guide — PulseTap

## 1. Generate Your Upload Keystore (One-Time)

```bash
keytool -genkey -v \
  -keystore ~/pulsetap-upload.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias pulsetap-upload
```

Copy `android/key.properties.example` → `android/key.properties` and fill in your keystore path and passwords (`android/key.properties` and `*.jks` are gitignored).

## 2. Build the Signed Android App Bundle (`.aab`)

```bash
JAVA_HOME=/usr/lib/jvm/java-17-openjdk fvm flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

## 3. Store Assets Included
- **App Icon (512×512):** `assets/images/app_icon.png`
- **Feature Graphic (1024×500):** `assets/store/feature_graphic_1024x500.png`
- **Privacy Policy:** `PRIVACY_POLICY.md` (enable GitHub Pages on `prinako/pulsetap` or link the raw/rendered GitHub page)

## 4. Play Console Accessibility Declaration (Required)
- Under **App Content → Sensitive permissions and APIs → Accessibility API**, declare that PulseTap uses `AccessibilityService` (`canPerformGestures="true"`, `canRetrieveWindowContent="false"`) to assist users with automated tap/swipe/pinch gestures and Volume-Down emergency stop.
- Record a 20–30s unlisted YouTube video showing:
  1. Opening PulseTap → **Access** tab
  2. Tapping **Enable** on Accessibility Service → the in-app **Prominent Disclosure** dialog appearing
  3. Tapping **Accept & Open Settings** and enabling **PulseTap Service**
  4. Launching a script overlay and stopping it with Volume-Down

## 5. Store Listing Copy

### English (`en-US`)
- **Short description (≤80 chars):**
  `Precision Android auto-clicker with multi-target swipes, vision & schedules.`
- **Full description:**
  `PulseTap is a clean, offline-first gesture automation utility for Android. Create single-target or multi-step tap, swipe, and pinch scripts with customizable delays, durations, anti-detection jitter, and conditional branching. Add optional Color Match or Image Template Match steps, Notification Triggers, Scheduled Runs, and pinned home-screen shortcuts — with zero ads, zero trackers, and an instant Volume-Down emergency stop.`

### Português (`pt-BR`)
- **Descrição curta (≤80 caracteres):**
  `Auto-clicker preciso com toques, deslizes, visão de tela e agendamentos.`
- **Descrição completa:**
  `O PulseTap é um utilitário offline e moderno de automação de gestos para Android. Crie scripts de alvo único ou múltiplos alvos com toques, deslizes e pinças, atrasos configuráveis, desvio anti-detecção e desvios condicionais. Adicione detecção de Cor ou Imagem, Gatilhos de Notificação, Agendamentos e atalhos na tela inicial — sem anúncios, sem rastreadores e com parada de emergência pelo botão Volume-Menos.`

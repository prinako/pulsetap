# PulseTap Privacy Policy / Política de Privacidade

**Last updated:** December 28, 2026

---

## English (en-US)

PulseTap (`online.prinako.pulsetap.app`) is an offline-first Android gesture automation utility. Your privacy is a core design principle:

1. **No Personal Data Collection or Sharing**
   - PulseTap does **not** collect, store externally, sell, or share any personal data, analytics, crash telemetry, or advertising identifiers.
   - PulseTap contains **no** third-party ad networks or tracking SDKs and does not require an account or internet connection.

2. **Local Storage Only**
   - Scripts, trigger rules, schedules, settings, and execution logs are stored exclusively on your device inside local SQLite (`pulsetap.db`) and `SharedPreferences`.
   - Uninstalling PulseTap permanently removes all local app data.

3. **Sensitive Android Permissions Disclosure**
   - **AccessibilityService (`BIND_ACCESSIBILITY_SERVICE`):** Used strictly to dispatch user-configured tap, swipe, and pinch gestures, render the floating control overlay, and detect the Volume-Down emergency stop key. PulseTap sets `android:canRetrieveWindowContent="false"` and never reads screen text, passwords, or private UI content.
   - **Screen Capture (`FOREGROUND_SERVICE_MEDIA_PROJECTION`):** Used only when you explicitly start Screen Vision for Color Match or Image Template Match steps. Captured frames are processed entirely in memory on-device and immediately recycled; nothing is uploaded or shared.
   - **Notification Access (`BIND_NOTIFICATION_LISTENER_SERVICE`):** Optional. Used only if you create Notification Triggers to match incoming notification package/title/body filters locally on-device.
   - **Exact Alarms (`SCHEDULE_EXACT_ALARM`) & Boot (`RECEIVE_BOOT_COMPLETED`):** Optional. Used solely to run your saved schedules on time after device restarts.

4. **Contact**
   - For privacy questions, open an issue at https://github.com/prinako/pulsetap/issues.

---

## Português (pt-BR)

O PulseTap (`online.prinako.pulsetap.app`) é um utilitário Android offline de automação de gestos. Sua privacidade é prioridade:

1. **Nenhuma Coleta ou Compartilhamento de Dados**
   - O PulseTap **não** coleta, envia, vende nem compartilha dados pessoais, telemetria, analytics ou identificadores de publicidade.
   - O aplicativo **não** contém redes de anúncios nem SDKs de rastreamento e não exige conta ou internet.

2. **Armazenamento Apenas Local**
   - Scripts, gatilhos, agendamentos, ajustes e registros de execução ficam salvos exclusivamente no seu dispositivo (SQLite local `pulsetap.db` e `SharedPreferences`).

3. **Uso de Permissões Sensíveis do Android**
   - **Serviço de Acessibilidade (`BIND_ACCESSIBILITY_SERVICE`):** Usado estritamente para executar toques, deslizes e pinças configurados por você, exibir a barra flutuante e ativar a parada de emergência pelo botão Volume-Menos. Com `android:canRetrieveWindowContent="false"`, o app nunca lê textos, senhas ou conteúdo da tela.
   - **Captura de Tela (`FOREGROUND_SERVICE_MEDIA_PROJECTION`):** Usada apenas quando você ativa a Visão de Tela para passos de Cor ou Imagem. Os quadros são processados localmente na memória e descartados imediatamente.
   - **Acesso a Notificações (`BIND_NOTIFICATION_LISTENER_SERVICE`):** Opcional. Usado somente para comparar filtros de Gatilhos de Notificação localmente.
   - **Alarmes Exatos e Inicialização:** Opcionais. Usados apenas para executar agendamentos salvos no horário configurado.

4. **Contato**
   - Para dúvidas sobre privacidade, abra uma issue em https://github.com/prinako/pulsetap/issues.

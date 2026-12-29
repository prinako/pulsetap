import 'dart:ui';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class AppStrings {
  const AppStrings({
    required this.localeCode,
    required this.appName,
    required this.navScripts,
    required this.navTriggers,
    required this.navLogs,
    required this.navAccess,
    required this.navSettings,
    required this.newScript,
    required this.quickLaunch,
    required this.singleTarget,
    required this.singleTargetSub,
    required this.multiTarget,
    required this.multiTargetSub,
    required this.savedScriptsTitle,
    required this.noScriptsTitle,
    required this.noScriptsSub,
    required this.createScript,
    required this.accessibilityNeeded,
    required this.accessibilityNeededSub,
    required this.engineReady,
    required this.engineReadySub,
    required this.overlayActive,
    required this.overlayActiveSub,
    required this.runningCycles,
    required this.setup,
    required this.hide,
    required this.edit,
    required this.duplicate,
    required this.delete,
    required this.exportJson,
    required this.importJson,
    required this.pinShortcut,
    required this.shortcutPinned,
    required this.shortcutUnsupported,
    required this.jsonCopied,
    required this.importJsonHint,
    required this.invalidJson,
    required this.scriptImported,
    required this.allFolders,
    required this.folderLabel,
    required this.singleBadge,
    required this.multiBadge,
    required this.tapUnit,
    required this.swipeUnit,
    required this.visionUnit,
    required this.infinite,
    required this.cyclesUnit,
    required this.enableAccessibilityFirst,
    required this.overlayLaunchedFor,
    required this.couldNotLaunchOverlay,
    required this.launchOverlayTooltip,
    required this.editScriptTitle,
    required this.save,
    required this.scriptName,
    required this.stopCondition,
    required this.cycles,
    required this.timer,
    required this.numberOfCycles,
    required this.runDurationSeconds,
    required this.targetsTitle,
    required this.tap,
    required this.swipe,
    required this.pinch,
    required this.colorMatch,
    required this.imageMatch,
    required this.configureTarget,
    required this.startX,
    required this.startY,
    required this.endX,
    required this.endY,
    required this.delayAfterMs,
    required this.durationMs,
    required this.randomOffsetPx,
    required this.repeats,
    required this.targetColorHex,
    required this.colorTolerance,
    required this.templatePath,
    required this.matchThreshold,
    required this.timeoutMs,
    required this.onMatchJump,
    required this.onMissAction,
    required this.onMissJump,
    required this.missSkip,
    required this.missWait,
    required this.missJump,
    required this.missStop,
    required this.applyChanges,
    required this.delayShort,
    required this.durShort,
    required this.accessAndPermissions,
    required this.refresh,
    required this.setupProgress,
    required this.grantedOfTotal,
    required this.accessibilityService,
    required this.accessibilityServiceSub,
    required this.displayOverApps,
    required this.displayOverAppsSub,
    required this.notifications,
    required this.notificationsSub,
    required this.ignoreBatteryOpt,
    required this.ignoreBatteryOptSub,
    required this.notificationAccess,
    required this.notificationAccessSub,
    required this.exactAlarms,
    required this.exactAlarmsSub,
    required this.screenCapture,
    required this.screenCaptureSub,
    required this.startCapture,
    required this.stopCapture,
    required this.requiredBadge,
    required this.recommendedBadge,
    required this.optionalBadge,
    required this.active,
    required this.enable,
    required this.sideloadTipTitle,
    required this.sideloadTipBody,
    required this.settingsTitle,
    required this.reset,
    required this.restoredDefaults,
    required this.languageGroup,
    required this.languageSystem,
    required this.languageEnUs,
    required this.languagePtBr,
    required this.overlayMarkerPreview,
    required this.overlayAppearance,
    required this.targetMarkerSize,
    required this.targetMarkerOpacity,
    required this.defaultGestureTiming,
    required this.clickInterval,
    required this.tapHoldDuration,
    required this.swipeDuration,
    required this.antiDetectionOffset,
    required this.executionLogs,
    required this.clearLogs,
    required this.filterAll,
    required this.filterInfo,
    required this.filterWarn,
    required this.filterError,
    required this.noLogsYet,
    required this.untitledScript,
    required this.copySuffix,
    required this.automationTitle,
    required this.notifTriggersTab,
    required this.schedulesTab,
    required this.newRule,
    required this.newSchedule,
    required this.noRulesYet,
    required this.noSchedulesYet,
    required this.createScriptFirst,
    required this.ruleName,
    required this.packageFilter,
    required this.titleContains,
    required this.textContains,
    required this.cooldownMs,
    required this.targetScript,
    required this.scheduleName,
    required this.timeLabel,
    required this.repeatDays,
    required this.oneShot,
    required this.everyDay,
    required this.autoStartRun,
    required this.cancel,
    required this.importAction,
    required this.accessibilityDisclosureTitle,
    required this.accessibilityDisclosureBody,
    required this.accessibilityDisclosurePrivacy,
    required this.decline,
    required this.acceptAndContinue,
    required this.aboutGroup,
    required this.privacyPolicy,
    required this.privacyPolicySub,
    required this.privacyPolicyOnlineUrl,
    required this.copyUrl,
    required this.urlCopied,
    required this.privacyPolicyFullText,
  });

  final String localeCode;
  final String appName;
  final String navScripts;
  final String navTriggers;
  final String navLogs;
  final String navAccess;
  final String navSettings;
  final String newScript;
  final String quickLaunch;
  final String singleTarget;
  final String singleTargetSub;
  final String multiTarget;
  final String multiTargetSub;
  final String Function(int count) savedScriptsTitle;
  final String noScriptsTitle;
  final String noScriptsSub;
  final String createScript;
  final String accessibilityNeeded;
  final String accessibilityNeededSub;
  final String engineReady;
  final String engineReadySub;
  final String overlayActive;
  final String overlayActiveSub;
  final String Function(int cycles) runningCycles;
  final String setup;
  final String hide;
  final String edit;
  final String duplicate;
  final String delete;
  final String exportJson;
  final String importJson;
  final String pinShortcut;
  final String shortcutPinned;
  final String shortcutUnsupported;
  final String jsonCopied;
  final String importJsonHint;
  final String invalidJson;
  final String scriptImported;
  final String allFolders;
  final String folderLabel;
  final String singleBadge;
  final String multiBadge;
  final String tapUnit;
  final String swipeUnit;
  final String visionUnit;
  final String infinite;
  final String Function(int cycles) cyclesUnit;
  final String enableAccessibilityFirst;
  final String Function(String name) overlayLaunchedFor;
  final String couldNotLaunchOverlay;
  final String launchOverlayTooltip;
  final String editScriptTitle;
  final String save;
  final String scriptName;
  final String stopCondition;
  final String cycles;
  final String timer;
  final String numberOfCycles;
  final String runDurationSeconds;
  final String Function(int count) targetsTitle;
  final String tap;
  final String swipe;
  final String pinch;
  final String colorMatch;
  final String imageMatch;
  final String Function(int number) configureTarget;
  final String startX;
  final String startY;
  final String endX;
  final String endY;
  final String delayAfterMs;
  final String durationMs;
  final String randomOffsetPx;
  final String repeats;
  final String targetColorHex;
  final String colorTolerance;
  final String templatePath;
  final String matchThreshold;
  final String timeoutMs;
  final String onMatchJump;
  final String onMissAction;
  final String onMissJump;
  final String missSkip;
  final String missWait;
  final String missJump;
  final String missStop;
  final String applyChanges;
  final String delayShort;
  final String durShort;
  final String accessAndPermissions;
  final String refresh;
  final String setupProgress;
  final String Function(int granted, int total) grantedOfTotal;
  final String accessibilityService;
  final String accessibilityServiceSub;
  final String displayOverApps;
  final String displayOverAppsSub;
  final String notifications;
  final String notificationsSub;
  final String ignoreBatteryOpt;
  final String ignoreBatteryOptSub;
  final String notificationAccess;
  final String notificationAccessSub;
  final String exactAlarms;
  final String exactAlarmsSub;
  final String screenCapture;
  final String screenCaptureSub;
  final String startCapture;
  final String stopCapture;
  final String requiredBadge;
  final String recommendedBadge;
  final String optionalBadge;
  final String active;
  final String enable;
  final String sideloadTipTitle;
  final String sideloadTipBody;
  final String settingsTitle;
  final String reset;
  final String restoredDefaults;
  final String languageGroup;
  final String languageSystem;
  final String languageEnUs;
  final String languagePtBr;
  final String overlayMarkerPreview;
  final String overlayAppearance;
  final String targetMarkerSize;
  final String targetMarkerOpacity;
  final String defaultGestureTiming;
  final String clickInterval;
  final String tapHoldDuration;
  final String swipeDuration;
  final String antiDetectionOffset;
  final String executionLogs;
  final String clearLogs;
  final String filterAll;
  final String filterInfo;
  final String filterWarn;
  final String filterError;
  final String noLogsYet;
  final String untitledScript;
  final String copySuffix;
  final String automationTitle;
  final String notifTriggersTab;
  final String schedulesTab;
  final String newRule;
  final String newSchedule;
  final String noRulesYet;
  final String noSchedulesYet;
  final String createScriptFirst;
  final String ruleName;
  final String packageFilter;
  final String titleContains;
  final String textContains;
  final String cooldownMs;
  final String targetScript;
  final String scheduleName;
  final String timeLabel;
  final String repeatDays;
  final String oneShot;
  final String everyDay;
  final String autoStartRun;
  final String cancel;
  final String importAction;
  final String accessibilityDisclosureTitle;
  final String accessibilityDisclosureBody;
  final String accessibilityDisclosurePrivacy;
  final String decline;
  final String acceptAndContinue;
  final String aboutGroup;
  final String privacyPolicy;
  final String privacyPolicySub;
  final String privacyPolicyOnlineUrl;
  final String copyUrl;
  final String urlCopied;
  final String privacyPolicyFullText;

  static AppStrings resolve(String localeCode, [Locale? systemLocale]) {
    if (localeCode == 'pt_BR') return ptBr;
    if (localeCode == 'en_US') return enUs;
    final lang = (systemLocale ?? PlatformDispatcher.instance.locale).languageCode;
    return lang.toLowerCase().startsWith('pt') ? ptBr : enUs;
  }

  static final enUs = AppStrings(
    localeCode: 'en_US',
    appName: 'PulseTap',
    navScripts: 'Scripts',
    navTriggers: 'Triggers',
    navLogs: 'Logs',
    navAccess: 'Access',
    navSettings: 'Settings',
    newScript: 'New Script',
    quickLaunch: 'Quick Launch',
    singleTarget: 'Single Target',
    singleTargetSub: 'Rapid single-point tap',
    multiTarget: 'Multi Target',
    multiTargetSub: 'Tap & swipe sequence',
    savedScriptsTitle: (c) => 'Saved Scripts ($c)',
    noScriptsTitle: 'No saved scripts yet',
    noScriptsSub:
        'Launch a quick mode above or build a custom tap & swipe sequence.',
    createScript: 'Create Script',
    accessibilityNeeded: 'Accessibility Service Needed',
    accessibilityNeededSub:
        'Grant Accessibility access so PulseTap can dispatch gestures.',
    engineReady: 'Engine Ready',
    engineReadySub:
        'Pick a quick mode or saved script to launch the floating bar.',
    overlayActive: 'Overlay Active',
    overlayActiveSub:
        'Use the floating control bar to drag targets or press Volume-Down to stop.',
    runningCycles: (c) => 'Running • $c cycles',
    setup: 'Setup',
    hide: 'Hide',
    edit: 'Edit',
    duplicate: 'Duplicate',
    delete: 'Delete',
    exportJson: 'Export JSON',
    importJson: 'Import JSON',
    pinShortcut: 'Pin to Home Screen',
    shortcutPinned: 'Home-screen shortcut requested',
    shortcutUnsupported: 'Launcher does not support pinned shortcuts',
    jsonCopied: 'Script JSON copied to clipboard',
    importJsonHint: 'Paste PulseTap script JSON here...',
    invalidJson: 'Invalid script JSON',
    scriptImported: 'Script imported',
    allFolders: 'All',
    folderLabel: 'Folder / Tag (optional)',
    singleBadge: 'SINGLE',
    multiBadge: 'MULTI',
    tapUnit: 'tap',
    swipeUnit: 'swipe',
    visionUnit: 'vision',
    infinite: 'Infinite',
    cyclesUnit: (c) => '$c cycles',
    enableAccessibilityFirst: 'Enable the Accessibility Service first.',
    overlayLaunchedFor: (n) => 'Overlay launched for "$n"',
    couldNotLaunchOverlay: 'Could not launch overlay',
    launchOverlayTooltip: 'Launch Overlay',
    editScriptTitle: 'Edit Script',
    save: 'Save',
    scriptName: 'Script Name',
    stopCondition: 'Stop Condition',
    cycles: 'Cycles',
    timer: 'Timer',
    numberOfCycles: 'Number of cycles',
    runDurationSeconds: 'Run duration (seconds)',
    targetsTitle: (c) => 'Targets ($c)',
    tap: 'Tap',
    swipe: 'Swipe',
    pinch: 'Pinch',
    colorMatch: 'Color',
    imageMatch: 'Image',
    configureTarget: (n) => 'Configure Target #$n',
    startX: 'Start X (px)',
    startY: 'Start Y (px)',
    endX: 'End X (px)',
    endY: 'End Y (px)',
    delayAfterMs: 'Delay after (ms)',
    durationMs: 'Duration (ms)',
    randomOffsetPx: 'Random offset (px)',
    repeats: 'Repeats',
    targetColorHex: 'Target Color (#RRGGBB)',
    colorTolerance: 'Tolerance (0-255)',
    templatePath: 'Template PNG path',
    matchThreshold: 'Confidence (0.3-0.99)',
    timeoutMs: 'Timeout (ms)',
    onMatchJump: 'On match jump to # (optional)',
    onMissAction: 'On miss',
    onMissJump: 'On miss jump to #',
    missSkip: 'Skip',
    missWait: 'Retry',
    missJump: 'Jump',
    missStop: 'Stop',
    applyChanges: 'Apply Changes',
    delayShort: 'Delay',
    durShort: 'Dur',
    accessAndPermissions: 'Access & Permissions',
    refresh: 'Refresh',
    setupProgress: 'Setup Progress',
    grantedOfTotal: (g, t) => '$g / $t granted',
    accessibilityService: 'Accessibility Service',
    accessibilityServiceSub:
        'Allows PulseTap to perform taps, swipes, pinches, and Volume-Down stop.',
    displayOverApps: 'Display Over Other Apps',
    displayOverAppsSub:
        'Keeps target markers reliable across all Android OEM skins.',
    notifications: 'Notifications',
    notificationsSub: 'Status updates on Android 13+.',
    ignoreBatteryOpt: 'Ignore Battery Optimizations',
    ignoreBatteryOptSub:
        'Prevents Android from pausing long click loops in the background.',
    notificationAccess: 'Notification Access',
    notificationAccessSub:
        'Required for Notification Triggers to detect incoming notifications.',
    exactAlarms: 'Exact Alarms',
    exactAlarmsSub: 'Required for Scheduled Runs to fire on time.',
    screenCapture: 'Screen Capture (Vision)',
    screenCaptureSub:
        'Required for Color Match and Image Template Match steps.',
    startCapture: 'Start',
    stopCapture: 'Stop',
    requiredBadge: 'REQUIRED',
    recommendedBadge: 'RECOMMENDED',
    optionalBadge: 'OPTIONAL',
    active: 'Active',
    enable: 'Enable',
    sideloadTipTitle: 'Android 13+ Sideload Tip',
    sideloadTipBody:
        'If the Accessibility toggle is greyed out after installing via APK, open App Info → menu (⋮) → "Allow restricted settings", then return here.',
    settingsTitle: 'Settings',
    reset: 'Reset',
    restoredDefaults: 'Restored default settings',
    languageGroup: 'Language',
    languageSystem: 'System',
    languageEnUs: 'English (US)',
    languagePtBr: 'Português (BR)',
    overlayMarkerPreview: 'Overlay Marker Preview',
    overlayAppearance: 'Overlay Appearance',
    targetMarkerSize: 'Target Marker Size',
    targetMarkerOpacity: 'Target Marker Opacity',
    defaultGestureTiming: 'Default Gesture Timing',
    clickInterval: 'Click Interval',
    tapHoldDuration: 'Tap Hold Duration',
    swipeDuration: 'Swipe Duration',
    antiDetectionOffset: 'Anti-Detection Offset',
    executionLogs: 'Execution Logs',
    clearLogs: 'Clear Logs',
    filterAll: 'ALL',
    filterInfo: 'INFO',
    filterWarn: 'WARN',
    filterError: 'ERROR',
    noLogsYet: 'No execution logs recorded yet',
    untitledScript: 'Untitled Script',
    copySuffix: '(Copy)',
    automationTitle: 'Triggers & Schedules',
    notifTriggersTab: 'Notifications',
    schedulesTab: 'Schedules',
    newRule: 'New Trigger',
    newSchedule: 'New Schedule',
    noRulesYet: 'No notification triggers yet',
    noSchedulesYet: 'No scheduled runs yet',
    createScriptFirst: 'Create at least one script first.',
    ruleName: 'Rule Name',
    packageFilter: 'App package (optional, e.g. com.whatsapp)',
    titleContains: 'Title contains (optional)',
    textContains: 'Body contains (optional)',
    cooldownMs: 'Cooldown (ms)',
    targetScript: 'Script to launch',
    scheduleName: 'Schedule Name',
    timeLabel: 'Time (HH:MM)',
    repeatDays: 'Repeat Days',
    oneShot: 'One-shot',
    everyDay: 'Every day',
    autoStartRun: 'Auto-start clicking immediately',
    cancel: 'Cancel',
    importAction: 'Import',
    accessibilityDisclosureTitle: 'Accessibility Service Disclosure',
    accessibilityDisclosureBody:
        'PulseTap uses the Android AccessibilityService API exclusively to perform the automated tap, swipe, and pinch gestures you configure, display the floating control overlay, and support the Volume-Down emergency stop.',
    accessibilityDisclosurePrivacy:
        'Privacy guarantee: PulseTap does NOT read screen text, passwords, or personal messages, and does NOT collect, transmit, or share any data off your device.',
    decline: 'Decline',
    acceptAndContinue: 'Accept & Open Settings',
    aboutGroup: 'About & Privacy',
    privacyPolicy: 'Privacy Policy',
    privacyPolicySub: '100% offline • No data collected or shared',
    privacyPolicyOnlineUrl: 'Public Webpage URL',
    copyUrl: 'Copy URL',
    urlCopied: 'Privacy Policy URL copied',
    privacyPolicyFullText:
        'PulseTap (online.prinako.pulsetap.app) is a 100% offline Android gesture automation utility.\n\n'
        '1. No Data Collection or Sharing\n'
        'PulseTap does not collect, transmit, sell, or share any personal or sensitive data with the developer or any third party. There are no ads, analytics, or trackers.\n\n'
        '2. Local Storage Only\n'
        'Scripts, notification rules, schedules, settings, and logs stay exclusively on your device (SQLite & SharedPreferences). Uninstalling removes all local data.\n\n'
        '3. Sensitive Permissions\n'
        '• AccessibilityService: Used strictly to dispatch tap, swipe, and pinch gestures, display the floating bar, and handle Volume-Down emergency stop. Window content retrieval is disabled.\n'
        '• Screen Capture (MediaProjection): Optional, processed only in memory for Color/Image Match steps and immediately recycled.\n'
        '• Notification Access & Exact Alarms: Optional, used only locally for user-created Notification Triggers and Schedules.',
  );

  static final ptBr = AppStrings(
    localeCode: 'pt_BR',
    appName: 'PulseTap',
    navScripts: 'Scripts',
    navTriggers: 'Gatilhos',
    navLogs: 'Registros',
    navAccess: 'Acesso',
    navSettings: 'Ajustes',
    newScript: 'Novo Script',
    quickLaunch: 'Início Rápido',
    singleTarget: 'Alvo Único',
    singleTargetSub: 'Toque rápido em 1 ponto',
    multiTarget: 'Múltiplos Alvos',
    multiTargetSub: 'Sequência de toques e deslizes',
    savedScriptsTitle: (c) => 'Scripts Salvos ($c)',
    noScriptsTitle: 'Nenhum script salvo ainda',
    noScriptsSub:
        'Inicie um modo rápido acima ou crie uma sequência personalizada.',
    createScript: 'Criar Script',
    accessibilityNeeded: 'Acessibilidade Necessária',
    accessibilityNeededSub:
        'Ative o serviço de Acessibilidade para o PulseTap executar gestos.',
    engineReady: 'Motor Pronto',
    engineReadySub:
        'Escolha um modo rápido ou script salvo para abrir a barra flutuante.',
    overlayActive: 'Sobreposição Ativa',
    overlayActiveSub:
        'Arraste os alvos pela barra flutuante ou aperte Volume-Menos para parar.',
    runningCycles: (c) => 'Executando • $c ciclos',
    setup: 'Configurar',
    hide: 'Ocultar',
    edit: 'Editar',
    duplicate: 'Duplicar',
    delete: 'Excluir',
    exportJson: 'Exportar JSON',
    importJson: 'Importar JSON',
    pinShortcut: 'Fixar na Tela Inicial',
    shortcutPinned: 'Atalho na tela inicial solicitado',
    shortcutUnsupported: 'O launcher não suporta atalhos fixados',
    jsonCopied: 'JSON do script copiado',
    importJsonHint: 'Cole o JSON do script PulseTap aqui...',
    invalidJson: 'JSON de script inválido',
    scriptImported: 'Script importado',
    allFolders: 'Todos',
    folderLabel: 'Pasta / Tag (opcional)',
    singleBadge: 'ÚNICO',
    multiBadge: 'MULTI',
    tapUnit: 'toque',
    swipeUnit: 'deslize',
    visionUnit: 'visão',
    infinite: 'Infinito',
    cyclesUnit: (c) => '$c ciclos',
    enableAccessibilityFirst: 'Ative o Serviço de Acessibilidade primeiro.',
    overlayLaunchedFor: (n) => 'Barra flutuante aberta para "$n"',
    couldNotLaunchOverlay: 'Não foi possível abrir a sobreposição',
    launchOverlayTooltip: 'Abrir Barra Flutuante',
    editScriptTitle: 'Editar Script',
    save: 'Salvar',
    scriptName: 'Nome do Script',
    stopCondition: 'Condição de Parada',
    cycles: 'Ciclos',
    timer: 'Tempo',
    numberOfCycles: 'Número de ciclos',
    runDurationSeconds: 'Duração (segundos)',
    targetsTitle: (c) => 'Alvos ($c)',
    tap: 'Toque',
    swipe: 'Deslize',
    pinch: 'Pinça',
    colorMatch: 'Cor',
    imageMatch: 'Imagem',
    configureTarget: (n) => 'Configurar Alvo #$n',
    startX: 'X Inicial (px)',
    startY: 'Y Inicial (px)',
    endX: 'X Final (px)',
    endY: 'Y Final (px)',
    delayAfterMs: 'Atraso após (ms)',
    durationMs: 'Duração (ms)',
    randomOffsetPx: 'Desvio aleatório (px)',
    repeats: 'Repetições',
    targetColorHex: 'Cor Alvo (#RRGGBB)',
    colorTolerance: 'Tolerância (0-255)',
    templatePath: 'Caminho PNG do modelo',
    matchThreshold: 'Confiança (0.3-0.99)',
    timeoutMs: 'Tempo limite (ms)',
    onMatchJump: 'Se achar, pular para # (opcional)',
    onMissAction: 'Se não achar',
    onMissJump: 'Pular para # se falhar',
    missSkip: 'Pular',
    missWait: 'Repetir',
    missJump: 'Ir p/ #',
    missStop: 'Parar',
    applyChanges: 'Aplicar Alterações',
    delayShort: 'Atraso',
    durShort: 'Dur',
    accessAndPermissions: 'Acesso e Permissões',
    refresh: 'Atualizar',
    setupProgress: 'Progresso da Configuração',
    grantedOfTotal: (g, t) => '$g / $t concedidas',
    accessibilityService: 'Serviço de Acessibilidade',
    accessibilityServiceSub:
        'Permite toques, deslizes, pinças e parada por Volume-Menos.',
    displayOverApps: 'Sobrepor a Outros Apps',
    displayOverAppsSub:
        'Mantém os marcadores estáveis em todas as interfaces Android.',
    notifications: 'Notificações',
    notificationsSub: 'Avisos de status no Android 13+.',
    ignoreBatteryOpt: 'Ignorar Otimização de Bateria',
    ignoreBatteryOptSub:
        'Evita que o Android pause loops longos em segundo plano.',
    notificationAccess: 'Acesso a Notificações',
    notificationAccessSub:
        'Necessário para os Gatilhos de Notificação detectarem alertas.',
    exactAlarms: 'Alarmes Exatos',
    exactAlarmsSub: 'Necessário para Agendamentos dispararem na hora certa.',
    screenCapture: 'Captura de Tela (Visão)',
    screenCaptureSub:
        'Necessária para passos de detecção de Cor e Imagem.',
    startCapture: 'Iniciar',
    stopCapture: 'Parar',
    requiredBadge: 'OBRIGATÓRIO',
    recommendedBadge: 'RECOMENDADO',
    optionalBadge: 'OPCIONAL',
    active: 'Ativo',
    enable: 'Ativar',
    sideloadTipTitle: 'Dica para APK no Android 13+',
    sideloadTipBody:
        'Se a opção de Acessibilidade aparecer bloqueada após instalar o APK, abra Informações do App → menu (⋮) → "Permitir configurações restritas" e volte aqui.',
    settingsTitle: 'Ajustes',
    reset: 'Redefinir',
    restoredDefaults: 'Configurações padrão restauradas',
    languageGroup: 'Idioma',
    languageSystem: 'Sistema',
    languageEnUs: 'English (US)',
    languagePtBr: 'Português (BR)',
    overlayMarkerPreview: 'Prévia dos Marcadores',
    overlayAppearance: 'Aparência da Sobreposição',
    targetMarkerSize: 'Tamanho do Marcador',
    targetMarkerOpacity: 'Opacidade do Marcador',
    defaultGestureTiming: 'Tempos Padrão dos Gestos',
    clickInterval: 'Intervalo entre Cliques',
    tapHoldDuration: 'Duração do Toque',
    swipeDuration: 'Duração do Deslize',
    antiDetectionOffset: 'Desvio Anti-Detecção',
    executionLogs: 'Registros de Execução',
    clearLogs: 'Limpar Registros',
    filterAll: 'TODOS',
    filterInfo: 'INFO',
    filterWarn: 'AVISO',
    filterError: 'ERRO',
    noLogsYet: 'Nenhum registro gravado ainda',
    untitledScript: 'Script sem nome',
    copySuffix: '(Cópia)',
    automationTitle: 'Gatilhos e Agendamentos',
    notifTriggersTab: 'Notificações',
    schedulesTab: 'Agendamentos',
    newRule: 'Novo Gatilho',
    newSchedule: 'Novo Agendamento',
    noRulesYet: 'Nenhum gatilho de notificação ainda',
    noSchedulesYet: 'Nenhum agendamento ainda',
    createScriptFirst: 'Crie pelo menos um script primeiro.',
    ruleName: 'Nome do Gatilho',
    packageFilter: 'Pacote do app (opcional, ex: com.whatsapp)',
    titleContains: 'Título contém (opcional)',
    textContains: 'Texto contém (opcional)',
    cooldownMs: 'Intervalo mínimo (ms)',
    targetScript: 'Script a executar',
    scheduleName: 'Nome do Agendamento',
    timeLabel: 'Horário (HH:MM)',
    repeatDays: 'Dias de Repetição',
    oneShot: 'Uma vez',
    everyDay: 'Todos os dias',
    autoStartRun: 'Iniciar cliques automaticamente',
    cancel: 'Cancelar',
    importAction: 'Importar',
    accessibilityDisclosureTitle: 'Aviso sobre o Serviço de Acessibilidade',
    accessibilityDisclosureBody:
        'O PulseTap utiliza a API AccessibilityService do Android exclusivamente para executar os gestos automáticos de toque, deslize e pinça configurados por você, exibir a barra flutuante e permitir a parada de emergência pelo botão Volume-Menos.',
    accessibilityDisclosurePrivacy:
        'Garantia de privacidade: o PulseTap NÃO lê textos da tela, senhas ou mensagens pessoais e NÃO coleta, transmite nem compartilha dados fora do seu dispositivo.',
    decline: 'Recusar',
    acceptAndContinue: 'Aceitar e Abrir Ajustes',
    aboutGroup: 'Sobre e Privacidade',
    privacyPolicy: 'Política de Privacidade',
    privacyPolicySub: '100% offline • Nenhum dado coletado ou compartilhado',
    privacyPolicyOnlineUrl: 'URL Pública da Página',
    copyUrl: 'Copiar URL',
    urlCopied: 'URL da Política de Privacidade copiada',
    privacyPolicyFullText:
        'O PulseTap (online.prinako.pulsetap.app) é um utilitário Android 100% offline de automação de gestos.\n\n'
        '1. Nenhuma Coleta ou Compartilhamento\n'
        'O PulseTap não coleta, transmite, vende nem compartilha dados pessoais ou sensíveis com o desenvolvedor ou terceiros. Sem anúncios, analytics ou rastreadores.\n\n'
        '2. Armazenamento Apenas Local\n'
        'Scripts, gatilhos, agendamentos, ajustes e registros ficam salvos exclusivamente no dispositivo (SQLite e SharedPreferences). Desinstalar apaga tudo.\n\n'
        '3. Permissões Sensíveis\n'
        '• Serviço de Acessibilidade: Usado estritamente para executar toques, deslizes e pinças, exibir a barra flutuante e detectar o botão Volume-Menos. A leitura de conteúdo da tela é desativada.\n'
        '• Captura de Tela (MediaProjection): Opcional, processada apenas em memória para Cor/Imagem e descartada imediatamente.\n'
        '• Acesso a Notificações e Alarmes Exatos: Opcionais, usados localmente para Gatilhos e Agendamentos.',
  );
}

class AppStringsScope extends InheritedWidget {
  const AppStringsScope({
    super.key,
    required this.strings,
    required super.child,
  });

  final AppStrings strings;

  static AppStrings of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStringsScope>();
    return scope?.strings ?? AppStrings.enUs;
  }

  @override
  bool updateShouldNotify(AppStringsScope oldWidget) {
    return oldWidget.strings.localeCode != strings.localeCode;
  }
}

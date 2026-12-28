import 'dart:ui';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class AppStrings {
  const AppStrings({
    required this.localeCode,
    required this.appName,
    required this.navScripts,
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
    required this.singleBadge,
    required this.multiBadge,
    required this.tapUnit,
    required this.swipeUnit,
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
    required this.configureTarget,
    required this.startX,
    required this.startY,
    required this.endX,
    required this.endY,
    required this.delayAfterMs,
    required this.durationMs,
    required this.randomOffsetPx,
    required this.repeats,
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
  });

  final String localeCode;
  final String appName;
  final String navScripts;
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
  final String singleBadge;
  final String multiBadge;
  final String tapUnit;
  final String swipeUnit;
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
  final String Function(int number) configureTarget;
  final String startX;
  final String startY;
  final String endX;
  final String endY;
  final String delayAfterMs;
  final String durationMs;
  final String randomOffsetPx;
  final String repeats;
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
        'Use the floating control bar to drag targets or start tapping.',
    runningCycles: (c) => 'Running • $c cycles',
    setup: 'Setup',
    hide: 'Hide',
    edit: 'Edit',
    duplicate: 'Duplicate',
    delete: 'Delete',
    singleBadge: 'SINGLE',
    multiBadge: 'MULTI',
    tapUnit: 'tap',
    swipeUnit: 'swipe',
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
    configureTarget: (n) => 'Configure Target #$n',
    startX: 'Start X (px)',
    startY: 'Start Y (px)',
    endX: 'End X (px)',
    endY: 'End Y (px)',
    delayAfterMs: 'Delay after (ms)',
    durationMs: 'Duration (ms)',
    randomOffsetPx: 'Random offset (px)',
    repeats: 'Repeats',
    applyChanges: 'Apply Changes',
    delayShort: 'Delay',
    durShort: 'Dur',
    accessAndPermissions: 'Access & Permissions',
    refresh: 'Refresh',
    setupProgress: 'Setup Progress',
    grantedOfTotal: (g, t) => '$g / $t granted',
    accessibilityService: 'Accessibility Service',
    accessibilityServiceSub:
        'Allows PulseTap to perform taps, swipes, and render the floating bar.',
    displayOverApps: 'Display Over Other Apps',
    displayOverAppsSub:
        'Keeps target markers reliable across all Android OEM skins.',
    notifications: 'Notifications',
    notificationsSub: 'Status updates on Android 13+.',
    ignoreBatteryOpt: 'Ignore Battery Optimizations',
    ignoreBatteryOptSub:
        'Prevents Android from pausing long click loops in the background.',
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
  );

  static final ptBr = AppStrings(
    localeCode: 'pt_BR',
    appName: 'PulseTap',
    navScripts: 'Scripts',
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
        'Use a barra flutuante para arrastar os alvos ou iniciar os toques.',
    runningCycles: (c) => 'Executando • $c ciclos',
    setup: 'Configurar',
    hide: 'Ocultar',
    edit: 'Editar',
    duplicate: 'Duplicar',
    delete: 'Excluir',
    singleBadge: 'ÚNICO',
    multiBadge: 'MULTI',
    tapUnit: 'toque',
    swipeUnit: 'deslize',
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
    configureTarget: (n) => 'Configurar Alvo #$n',
    startX: 'X Inicial (px)',
    startY: 'Y Inicial (px)',
    endX: 'X Final (px)',
    endY: 'Y Final (px)',
    delayAfterMs: 'Atraso após (ms)',
    durationMs: 'Duração (ms)',
    randomOffsetPx: 'Desvio aleatório (px)',
    repeats: 'Repetições',
    applyChanges: 'Aplicar Alterações',
    delayShort: 'Atraso',
    durShort: 'Dur',
    accessAndPermissions: 'Acesso e Permissões',
    refresh: 'Atualizar',
    setupProgress: 'Progresso da Configuração',
    grantedOfTotal: (g, t) => '$g / $t concedidas',
    accessibilityService: 'Serviço de Acessibilidade',
    accessibilityServiceSub:
        'Permite que o PulseTap execute toques, deslizes e a barra flutuante.',
    displayOverApps: 'Sobrepor a Outros Apps',
    displayOverAppsSub:
        'Mantém os marcadores estáveis em todas as interfaces Android.',
    notifications: 'Notificações',
    notificationsSub: 'Avisos de status no Android 13+.',
    ignoreBatteryOpt: 'Ignorar Otimização de Bateria',
    ignoreBatteryOptSub:
        'Evita que o Android pause loops longos em segundo plano.',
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

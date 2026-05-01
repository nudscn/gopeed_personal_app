import 'package:args/args.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:get/get.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:window_manager/window_manager.dart';

import 'api/api.dart' as api;
import 'app/modules/app/controllers/app_controller.dart';
import 'app/modules/app/views/app_view.dart';
import 'app/rpc/webview_rpc_service.dart';
import 'core/libgopeed_boot.dart';
import 'database/database.dart';
import 'i18n/message.dart';
import 'util/locale_manager.dart';
import 'util/log_util.dart';
import 'util/package_info.dart';
import 'util/scheme_register/scheme_register.dart';
import 'util/util.dart';

class StartupArgs {
  static const flagHidden = 'hidden';

  bool hiddenFromArgs = false;

  StartupArgs._();

  static StartupArgs parse(List<String> arguments) {
    final args = StartupArgs._();
    try {
      final parser = ArgParser()..addFlag(flagHidden);
      final results = parser.parse(arguments);
      args.hiddenFromArgs = results.flag(flagHidden);
    } catch (_) {
      // Ignore parse errors and continue with defaults.
    }
    return args;
  }
}

void main(List<String> arguments) async {
  WidgetsFlutterBinding.ensureInitialized();

  final args = StartupArgs.parse(arguments);

  await init(args);
  onStart();

  runApp(const AppView());
}

Future<void> init(StartupArgs args) async {
  if (Util.isMobile()) {
    FlutterForegroundTask.initCommunicationPort();
  }
  await Util.initStorageDir();
  await Database.instance.init();
  if (Util.isDesktop()) {
    await windowManager.ensureInitialized();
    final windowState = Database.instance.getWindowState();
    final runAsMenubarApp =
        Util.isMacos() && Database.instance.getRunAsMenubarApp();

    final windowOptions = WindowOptions(
      size: Size(windowState?.width ?? 800, windowState?.height ?? 600),
      center: true,
      skipTaskbar: runAsMenubarApp,
    );
    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.setPreventClose(true);
    });

    if (Util.isMacos()) {
      await hotKeyManager.unregisterAll();
      final hotKey = HotKey(
        key: PhysicalKeyboardKey.keyW,
        modifiers: [HotKeyModifier.meta],
        scope: HotKeyScope.inapp,
      );
      await hotKeyManager.register(
        hotKey,
        keyDownHandler: (_) {
          windowManager.hide();
        },
      );
    }
  }

  initLogger();

  try {
    await initPackageInfo();
  } catch (e) {
    logger.e('init package info fail', e);
  }

  final controller = Get.put(AppController(hiddenFromArgs: args.hiddenFromArgs));
  try {
    await controller.loadStartConfig();
    final startCfg = controller.startConfig.value;
    final webViewRpcConfig = await WebViewRpcService.instance.start();
    if (webViewRpcConfig != null) {
      startCfg.webViewRpcConfig = webViewRpcConfig;
    }
    controller.runningPort.value = await LibgopeedBoot.instance.start(startCfg);
    api.init(startCfg.network, controller.runningAddress(), startCfg.apiToken);
  } catch (e) {
    logger.e('libgopeed init fail', e);
  }

  try {
    await controller.loadDownloaderConfig();
  } catch (e) {
    logger.e('load config fail', e);
  }

  if (controller.downloaderConfig.value.extra.autoStartTasks) {
    try {
      await api.continueAllTasks(null);
      logger.i('auto-start tasks completed');
    } catch (e) {
      logger.w('auto-start tasks fail', e);
    }
  }

  () async {
    if (Util.isDesktop()) {
      try {
        registerUrlScheme('gopeed');
        if (controller.downloaderConfig.value.extra.defaultBtClient) {
          registerDefaultTorrentClient();
        }
      } catch (e) {
        logger.e('register scheme fail', e);
      }
    }
  }();
}

Future<void> onStart() async {
  if (kDebugMode) {
    final debugLang = getLocaleKey(debugLocale);
    final fullMessages = messages.keys[debugLang];
    messages.keys.keys.where((e) => e != debugLang).forEach((lang) {
      final langMessages = messages.keys[lang];
      if (langMessages == null) {
        logger.w('missing language: $lang');
        return;
      }
      final missingKeys =
          fullMessages!.keys.where((key) => langMessages[key] == null);
      if (missingKeys.isNotEmpty) {
        logger.w('missing language: $lang, keys: $missingKeys');
      }
    });
  }
}
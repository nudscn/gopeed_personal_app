import 'dart:io';

import 'package:get/get.dart';

import '../../../../api/api.dart';
import '../../../../api/model/extension.dart';
import '../../../../api/model/install_extension.dart';
import '../../../../api/model/switch_extension.dart';
import '../../../constants/fork_config.dart';

class ExtensionListItem {
  final Extension? installed;

  const ExtensionListItem({required this.installed});

  bool get isInstalled => installed != null;
  String get id => installed!.identity;
  String get title => installed!.title;
  String get author => installed!.author;
  String get description => installed!.description;
  String get version => installed!.version;
}

class ExtensionController extends GetxController {
  static const manualInstallBusyKey = '__manual_install__';

  final installedExtensions = <Extension>[].obs;
  final busyExtensionIds = <String>{}.obs;
  final loadingInstalled = false.obs;
  final showInstallTools = false.obs;

  bool pendingInstallHandled = false;

  @override
  Future<void> onInit() async {
    super.onInit();
    await loadInitialData();
  }

  Future<void> loadInitialData() async {
    await loadInstalled();
  }

  Future<void> loadInstalled({bool refreshUpdates = false}) async {
    loadingInstalled.value = true;
    try {
      installedExtensions.value = await getExtensions();
    } finally {
      loadingInstalled.value = false;
    }
  }

  void toggleInstallTools() {
    showInstallTools.value = !showInstallTools.value;
  }

  Future<void> installFromUrl(String url, {bool devInstall = false}) async {
    if (!enableManualExtensionUrlInstall &&
        !FileSystemEntity.isDirectorySync(url) &&
        !FileSystemEntity.isFileSync(url)) {
      throw UnsupportedError(
        'Remote extension installation is disabled in local mode.',
      );
    }

    await _runBusy(manualInstallBusyKey, () async {
      await installExtension(InstallExtension(devMode: devInstall, url: url));
      await loadInstalled();
    });
  }

  Future<void> toggleExtension(Extension extension, bool enabled) async {
    await _runBusy(extension.identity, () async {
      await switchExtension(
        extension.identity,
        SwitchExtension(status: enabled),
      );
      await loadInstalled();
    });
  }

  Future<void> removeExtension(Extension extension) async {
    await _runBusy(extension.identity, () async {
      await deleteExtension(extension.identity);
      await loadInstalled();
    });
  }

  Future<void> _runBusy(String id, Future<void> Function() action) async {
    if (busyExtensionIds.contains(id)) return;
    busyExtensionIds.add(id);
    try {
      await action();
    } finally {
      busyExtensionIds.remove(id);
    }
  }
}
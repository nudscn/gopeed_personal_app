import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'dart:async';

import 'package:gopeed/api/api.dart';
import 'package:gopeed/api/model/task.dart';

class TaskController extends GetxController {
  final tabIndex = 0.obs;
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final selectTask = Rx<Task?>(null);
  final selectedBtStats = Rxn<BtTaskStats>();
  final selectedBtStatsLoading = false.obs;

  Timer? _statsTimer;

  @override
  void onInit() {
    super.onInit();
    if (kIsWeb) {
      BrowserContextMenu.disableContextMenu();
    }
    ever<Task?>(selectTask, (task) async {
      if (task?.protocol == Protocol.bt) {
        await refreshSelectedBtStats();
      } else {
        selectedBtStats.value = null;
      }
    });
    _statsTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      final task = selectTask.value;
      if (task?.protocol != Protocol.bt || selectedBtStatsLoading.value) {
        return;
      }
      await refreshSelectedBtStats();
    });
  }

  @override
  void onClose() {
    _statsTimer?.cancel();
    super.onClose();
    if (kIsWeb) {
      BrowserContextMenu.enableContextMenu();
    }
  }

  Future<void> refreshSelectedBtStats() async {
    final task = selectTask.value;
    if (task == null || task.protocol != Protocol.bt) {
      selectedBtStats.value = null;
      return;
    }
    selectedBtStatsLoading.value = true;
    try {
      selectedBtStats.value = await getTaskStats(task.id);
    } catch (_) {
      // Ignore transient local API failures and keep the last visible stats.
    } finally {
      selectedBtStatsLoading.value = false;
    }
  }
}

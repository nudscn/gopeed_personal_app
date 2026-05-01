import 'package:get/get.dart';

class SettingController extends GetxController {
  final tapStatues = <String, bool>{}.obs;

  void clearTap() {
    tapStatues.updateAll((key, value) => false);
  }

  void onTap(String key) {
    clearTap();
    tapStatues[key] = true;
  }
}
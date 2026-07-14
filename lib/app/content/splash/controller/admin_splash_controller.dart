import 'package:get/get.dart';

class AdminSplashController extends GetxController {
  /// Flag: splash admin sudah ditampilkan atau belum
  final hasShownSplash = false.obs;

  void markShown() {
    hasShownSplash.value = true;
  }
}

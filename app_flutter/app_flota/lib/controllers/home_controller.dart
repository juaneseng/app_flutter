import 'package:get/get.dart';
import '../services/user_service.dart';
import '../theme/app_theme.dart';
import 'auth_controller.dart';

class HomeController extends GetxController {
  final isLoadingStats = false.obs;
  final statsTotal     = 0.obs;
  final statsPctAptos  = 100.obs;
  final tabIndex       = 0.obs;

  @override
  void onInit() {
    super.onInit();
    cargarStats();
  }

  Future<void> cargarStats() async {
    isLoadingStats.value = true;
    try {
      final stats = await OdooService.cargarEstadisticasMes();
      statsTotal.value    = stats['total']     ?? 0;
      statsPctAptos.value = stats['pct_aptos'] ?? 100;
    } catch (_) {}
    isLoadingStats.value = false;
  }

  Future<void> sincronizar() async {
    AppHaptics.light();
    try {
      await Get.find<AuthController>().syncVehiculo();
      await cargarStats();
    } catch (_) {}
  }
}

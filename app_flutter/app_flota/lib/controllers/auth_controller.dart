import 'package:get/get.dart';
import '../services/user_service.dart';
import '../models/vehicle_model.dart';
import '../models/driver_model.dart';

class AuthController extends GetxController {
  final isLoading = false.obs;
  final vehicle   = Rx<VehicleModel?>(null);
  final driver    = Rx<DriverModel?>(null);

  Future<String?> login(String email, String password) async {
    isLoading.value = true;
    final error = await OdooService.login(email, password);
    if (error == null) _syncFromService();
    isLoading.value = false;
    return error;
  }

  Future<void> syncVehiculo() async {
    await OdooService.sincronizarVehiculo();
    _syncFromService();
  }

  void _syncFromService() {
    vehicle.value = VehicleModel(
      id:             OdooService.vehiculoId ?? 0,
      plate:          OdooService.vehiculoPlaca,
      name:           OdooService.vehiculoNombre,
      internalNum:    OdooService.vehiculoNumInterno,
      odometer:       OdooService.vehiculoOdometro,
      status:         OdooService.vehiculoEstado,
      nextService:    OdooService.vehiculoProximoPreventivo,
      lastChecklist:  OdooService.vehiculoUltimoChecklist,
    );
    driver.value = DriverModel(
      userId:     OdooService.conductorUserId ?? 0,
      employeeId: OdooService.empleadoId ?? 0,
      name:       OdooService.conductorNombre,
    );
  }

  void logout() {
    vehicle.value = null;
    driver.value  = null;
  }
}

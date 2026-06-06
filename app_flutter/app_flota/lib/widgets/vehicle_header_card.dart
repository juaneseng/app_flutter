import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../theme/fleet_palette.dart';
import 'fleet_form_kit.dart';

class VehicleHeaderCard extends StatelessWidget {
  const VehicleHeaderCard({
    super.key,
    this.accentColor = FleetPalette.blue700,
    this.icon = Icons.directions_bus_filled_rounded,
  });

  final Color accentColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Obx(() {
      final vehicle = auth.vehicle.value;
      final plate = vehicle?.plate.isNotEmpty == true ? vehicle!.plate : '---';
      final name = vehicle?.name.isNotEmpty == true
          ? vehicle!.name
          : 'Sin vehiculo asignado';
      final internal = vehicle?.internalNum.isNotEmpty == true
          ? '#${vehicle!.internalNum}'
          : 'Unidad activa';
      final odometer = vehicle?.formattedOdometer ?? 'Sin odometro';
      final isOperative = vehicle?.isOperative ?? true;

      return Container(
        decoration: FleetDecor.whiteCard(),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        accentColor,
                        accentColor.withValues(alpha: 0.78),
                      ],
                    ),
                  ),
                  child: Icon(icon, color: FleetPalette.white, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              plate,
                              overflow: TextOverflow.ellipsis,
                              style: FleetText.displayPlate.copyWith(
                                fontSize: 26,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          FleetBadge(
                            text: internal,
                            color: accentColor,
                            background: accentColor.withValues(alpha: 0.12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        name,
                        style: FleetText.bodyMuted.copyWith(fontSize: 15),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FleetStatChip(
                    label: 'ESTADO',
                    value: isOperative ? 'Operativo' : 'En revision',
                    color: isOperative
                        ? FleetPalette.success
                        : FleetPalette.orange,
                    background: isOperative
                        ? FleetPalette.successSoft
                        : FleetPalette.orangeSoft,
                    icon: isOperative
                        ? Icons.verified_rounded
                        : Icons.build_circle_outlined,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FleetStatChip(
                    label: 'ODOMETRO',
                    value: odometer,
                    color: FleetPalette.blue700,
                    background: FleetPalette.blue100,
                    icon: Icons.speed_rounded,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

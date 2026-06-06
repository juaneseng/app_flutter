import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/home_controller.dart';
import '../theme/fleet_palette.dart';
import '../widgets/fleet_illustrations.dart';
import 'nuevo_checklist.dart';
import 'registrar_gasto.dart';
import 'registrar_tanqueo.dart';
import 'sincronizacion.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<HomeController>();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Obx(
        () => Scaffold(
          backgroundColor: FleetPalette.snow,
          body: IndexedStack(
            index: ctrl.tabIndex.value,
            children: [
              const _HomeTab(),
              const _PlaceholderTab(Icons.history_rounded, 'Historial'),
              const _PlaceholderTab(Icons.directions_bus_rounded, 'Vehiculo'),
              const _PlaceholderTab(Icons.person_outline_rounded, 'Perfil'),
            ],
          ),
          bottomNavigationBar: _BottomNav(ctrl),
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav(this.ctrl);

  final HomeController ctrl;

  static const _items = [
    _NavItem(icon: Icons.home_rounded, label: 'Inicio'),
    _NavItem(icon: Icons.history_rounded, label: 'Historial'),
    _NavItem(icon: Icons.directions_bus_rounded, label: 'Vehiculo'),
    _NavItem(icon: Icons.person_outline_rounded, label: 'Perfil'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
        child: Container(
          height: 92,
          decoration: FleetDecor.whiteCard(
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: _items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final active = ctrl.tabIndex.value == index;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    ctrl.tabIndex.value = index;
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 170),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: active
                              ? FleetPalette.blue700
                              : Colors.transparent,
                        ),
                        child: Icon(
                          item.icon,
                          size: 26,
                          color: active
                              ? FleetPalette.white
                              : Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.label,
                        style: FleetText.nav.copyWith(
                          color: active
                              ? FleetPalette.blue700
                              : Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 170),
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: active
                              ? FleetPalette.blue700
                              : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: FleetPalette.snow,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 30),
          decoration: FleetDecor.whiteCard(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: FleetPalette.blue700),
              const SizedBox(height: 12),
              Text(label, style: FleetText.sectionTitle),
              const SizedBox(height: 6),
              Text('Proximamente', style: FleetText.bodyMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab();

  void _navigate(Widget screen, {bool refresh = false}) {
    final ctrl = Get.find<HomeController>();
    Get.to(() => screen)?.then((_) {
      if (refresh) {
        ctrl.cargarStats();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final ctrl = Get.find<HomeController>();

    return RefreshIndicator(
      color: FleetPalette.blue700,
      backgroundColor: FleetPalette.white,
      onRefresh: ctrl.sincronizar,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: Obx(() {
              final vehicle = auth.vehicle.value;
              return Column(
                children: [
                  _buildHeader(),
                  Transform.translate(
                    offset: const Offset(0, -34),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: _buildOverviewCard(
                        ctrl,
                        vehicle?.shortLastCheck ?? '---',
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildVehicleCard(vehicle),
                        const SizedBox(height: 26),
                        Text('Acciones rapidas', style: FleetText.sectionTitle),
                        const SizedBox(height: 16),
                        _buildActions(),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final greeting = _greeting();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 74),
      decoration: const BoxDecoration(color: FleetPalette.blue900),
      child: SafeArea(
        bottom: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$greeting 👋',
                    style: FleetText.hero.copyWith(
                      fontSize: 34,
                      letterSpacing: -1.3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Todo al dia con tu vehiculo',
                    style: FleetText.heroBody.copyWith(fontSize: 17),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () =>
                  _navigate(const SincronizacionScreen(), refresh: true),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Icon(
                      Icons.notifications_none_rounded,
                      color: FleetPalette.white,
                      size: 38,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: FleetPalette.orange,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCard(HomeController ctrl, String lastCheck) {
    return Obx(() {
      if (ctrl.isLoadingStats.value) {
        return Container(
          height: 150,
          decoration: FleetDecor.whiteCard(),
          child: const Center(
            child: CircularProgressIndicator(color: FleetPalette.blue700),
          ),
        );
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 360;
          return Container(
            decoration: FleetDecor.whiteCard(),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
            child: Row(
              children: [
                Expanded(
                  child: _MetricItem(
                    icon: Icons.assignment_rounded,
                    iconColor: FleetPalette.blue700,
                    iconBackground: FleetPalette.blue100,
                    value: '${ctrl.statsTotal.value}',
                    label: compact ? 'Checklists' : 'Checklists\npendientes',
                    compact: compact,
                  ),
                ),
                _divider(compact: compact),
                Expanded(
                  child: _MetricItem(
                    icon: Icons.verified_user_outlined,
                    iconColor: FleetPalette.success,
                    iconBackground: FleetPalette.successSoft,
                    value: '${ctrl.statsPctAptos.value}%',
                    label: 'Aptos',
                    valueColor: FleetPalette.success,
                    compact: compact,
                  ),
                ),
                _divider(compact: compact),
                Expanded(
                  child: _MetricItem(
                    icon: Icons.access_time_rounded,
                    iconColor: FleetPalette.soft,
                    iconBackground: const Color(0xFFF0F3F9),
                    value: lastCheck,
                    label: compact ? 'Ultimo check' : 'Ultimo\ncheck',
                    valueColor: FleetPalette.ink,
                    compact: compact,
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }

  Widget _divider({bool compact = false}) {
    return Container(
      width: 1,
      height: compact ? 82 : 94,
      margin: EdgeInsets.symmetric(horizontal: compact ? 6 : 8),
      color: FleetPalette.line,
    );
  }

  Widget _buildVehicleCard(dynamic vehicle) {
    final plate = (vehicle?.plate?.isNotEmpty == true)
        ? vehicle.plate
        : 'JIRO24';
    final name = (vehicle?.name?.isNotEmpty == true)
        ? vehicle.name
        : 'Volvo Bus Kia Tales · 2023';
    final internal = (vehicle?.internalNum?.isNotEmpty == true)
        ? '#${vehicle.internalNum}'
        : '#1';
    final odometer = vehicle?.formattedOdometer ?? '3,000 km';
    final nextService = (vehicle?.nextService?.isNotEmpty == true)
        ? vehicle.nextService
        : 'Sin fecha definida';
    final isOperative = vehicle?.isOperative ?? true;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 390;
        return Container(
          decoration: FleetDecor.whiteCard(),
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (compact) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _vehicleIcon(),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _vehicleMainInfo(
                        plate: plate,
                        internal: internal,
                        name: name,
                        compact: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _StatusBadge(isOperative: isOperative, compact: true),
              ] else ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _vehicleIcon(),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _vehicleMainInfo(
                        plate: plate,
                        internal: internal,
                        name: name,
                        compact: false,
                      ),
                    ),
                    const SizedBox(width: 12),
                    _StatusBadge(isOperative: isOperative),
                  ],
                ),
              ],
              const SizedBox(height: 18),
              Container(height: 1, color: FleetPalette.line),
              const SizedBox(height: 18),
              if (compact) ...[
                _InfoPanel(
                  icon: Icons.calendar_month_outlined,
                  iconColor: FleetPalette.orange,
                  background: FleetPalette.orangeSoft,
                  title: 'PROXIMO PREVENTIVO',
                  value: nextService,
                  valueColor: FleetPalette.orange,
                  compact: true,
                ),
                const SizedBox(height: 14),
                _InfoPanel(
                  icon: Icons.speed_rounded,
                  iconColor: FleetPalette.success,
                  background: FleetPalette.successSoft,
                  title: 'ODOMETRO',
                  value: odometer,
                  valueColor: FleetPalette.success,
                  subtitle: 'Sincronizado',
                  subtitleIcon: Icons.sync_rounded,
                  compact: true,
                ),
              ] else ...[
                Row(
                  children: [
                    Expanded(
                      child: _InfoPanel(
                        icon: Icons.calendar_month_outlined,
                        iconColor: FleetPalette.orange,
                        background: FleetPalette.orangeSoft,
                        title: 'PROXIMO PREVENTIVO',
                        value: nextService,
                        valueColor: FleetPalette.orange,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _InfoPanel(
                        icon: Icons.speed_rounded,
                        iconColor: FleetPalette.success,
                        background: FleetPalette.successSoft,
                        title: 'ODOMETRO',
                        value: odometer,
                        valueColor: FleetPalette.success,
                        subtitle: 'Sincronizado',
                        subtitleIcon: Icons.sync_rounded,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _vehicleIcon() {
    return Container(
      width: 62,
      height: 62,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [FleetPalette.blue700, FleetPalette.blue800],
        ),
      ),
      child: const Icon(
        Icons.directions_bus_filled_rounded,
        color: FleetPalette.white,
        size: 34,
      ),
    );
  }

  Widget _vehicleMainInfo({
    required String plate,
    required String internal,
    required String name,
    required bool compact,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              plate,
              style: FleetText.displayPlate.copyWith(
                fontSize: compact ? 26 : 30,
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 12 : 16,
                vertical: compact ? 6 : 8,
              ),
              decoration: BoxDecoration(
                color: FleetPalette.blue100,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                internal,
                style: FleetText.body.copyWith(
                  color: FleetPalette.blue700,
                  fontSize: compact ? 14 : 16,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          name,
          maxLines: compact ? 3 : 2,
          overflow: TextOverflow.ellipsis,
          style: FleetText.bodyMuted.copyWith(fontSize: compact ? 15 : 16),
        ),
      ],
    );
  }

  Widget _buildActions() {
    final actions = [
      _ActionCardData(
        icon: Icons.assignment_rounded,
        title: 'Nuevo\nChecklist',
        color: FleetPalette.blue700,
        accent: FleetPalette.blue500,
        onTap: () => _navigate(const NuevoChecklist(), refresh: true),
      ),
      _ActionCardData(
        icon: Icons.local_gas_station_rounded,
        title: 'Registrar\nTanqueo',
        color: FleetPalette.orange,
        accent: const Color(0xFFFFA238),
        onTap: () => _navigate(const RegistrarTanqueo()),
      ),
      _ActionCardData(
        icon: Icons.receipt_long_rounded,
        title: 'Registrar\nGasto',
        color: FleetPalette.cyan,
        accent: const Color(0xFF1BB6C8),
        onTap: () => _navigate(const RegistrarGasto()),
      ),
      _ActionCardData(
        icon: Icons.cloud_sync_rounded,
        title: 'Ver\nSincronizacion',
        color: FleetPalette.blue800,
        accent: const Color(0xFF4A97FF),
        onTap: () => _navigate(const SincronizacionScreen(), refresh: true),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.88,
      ),
      itemBuilder: (context, index) => _ActionCard(data: actions[index]),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return '¡Buen dia!';
    if (hour < 18) return '¡Buena tarde!';
    return '¡Buena noche!';
  }
}

class _MetricItem extends StatelessWidget {
  const _MetricItem({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.value,
    required this.label,
    this.valueColor,
    this.compact = false,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String value;
  final String label;
  final Color? valueColor;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: compact ? 64 : 72,
          height: compact ? 64 : 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: iconBackground,
          ),
          child: Icon(icon, color: iconColor, size: compact ? 34 : 38),
        ),
        SizedBox(height: compact ? 8 : 10),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: FleetText.metric.copyWith(
              color: valueColor ?? FleetPalette.ink,
              fontSize: compact ? 24 : 28,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        SizedBox(height: compact ? 4 : 6),
        Text(
          label,
          style: FleetText.bodyMuted.copyWith(fontSize: compact ? 13 : 14),
          textAlign: TextAlign.center,
          maxLines: compact ? 2 : 3,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.isOperative, this.compact = false});

  final bool isOperative;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final background = isOperative
        ? FleetPalette.successSoft
        : FleetPalette.orangeSoft;
    final foreground = isOperative ? FleetPalette.success : FleetPalette.orange;
    final icon = isOperative
        ? Icons.check_rounded
        : Icons.warning_amber_rounded;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 14 : 18,
        vertical: compact ? 10 : 14,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: foreground.withValues(alpha: 0.35),
          width: 1.4,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 34 : 38,
            height: compact ? 34 : 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: foreground,
            ),
            child: Icon(
              icon,
              color: FleetPalette.white,
              size: compact ? 20 : 24,
            ),
          ),
          SizedBox(width: compact ? 10 : 12),
          Text(
            isOperative ? 'Operativo' : 'Pendiente',
            style: FleetText.cardTitle.copyWith(
              color: foreground,
              fontSize: compact ? 15 : 17,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({
    required this.icon,
    required this.iconColor,
    required this.background,
    required this.title,
    required this.value,
    required this.valueColor,
    this.subtitle,
    this.subtitleIcon,
    this.compact = false,
  });

  final IconData icon;
  final Color iconColor;
  final Color background;
  final String title;
  final String value;
  final Color valueColor;
  final String? subtitle;
  final IconData? subtitleIcon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: compact ? 0 : 168),
      padding: EdgeInsets.all(compact ? 16 : 18),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: compact ? 28 : 32),
          SizedBox(height: compact ? 12 : 14),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: FleetText.overline.copyWith(
              color: FleetPalette.ink,
              fontSize: compact ? 11 : 12,
            ),
          ),
          SizedBox(height: compact ? 12 : 18),
          Text(
            value,
            maxLines: compact ? 3 : 2,
            overflow: TextOverflow.ellipsis,
            style: FleetText.cardTitle.copyWith(
              fontSize: compact ? 16 : 18,
              color: valueColor,
            ),
          ),
          if (subtitle != null) ...[
            SizedBox(height: compact ? 10 : 14),
            Row(
              children: [
                Icon(
                  subtitleIcon,
                  color: valueColor.withValues(alpha: 0.75),
                  size: compact ? 18 : 22,
                ),
                SizedBox(width: compact ? 6 : 8),
                Expanded(
                  child: Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FleetText.bodyMuted.copyWith(
                      color: valueColor.withValues(alpha: 0.82),
                      fontSize: compact ? 14 : 15,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.data});

  final _ActionCardData data;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: data.onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: data.color,
            borderRadius: BorderRadius.circular(30),
            boxShadow: const [
              BoxShadow(
                color: Color(0x160E2A63),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: [
              FleetActionBackdrop(color: data.accent),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.center,
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: FleetPalette.white,
                        ),
                        child: Icon(data.icon, color: data.color, size: 50),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      constraints: const BoxConstraints(minHeight: 72),
                      alignment: Alignment.bottomLeft,
                      child: Text(
                        data.title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: FleetText.sectionTitle.copyWith(
                          color: FleetPalette.white,
                          fontSize: 20,
                          height: 1.05,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: FleetPalette.white.withValues(alpha: 0.30),
                          width: 2.2,
                        ),
                      ),
                      child: const Icon(
                        Icons.chevron_right_rounded,
                        color: FleetPalette.white,
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCardData {
  const _ActionCardData({
    required this.icon,
    required this.title,
    required this.color,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final Color color;
  final Color accent;
  final VoidCallback onTap;
}

class _NavItem {
  const _NavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

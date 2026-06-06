import 'package:flutter/material.dart';
import '../services/user_service.dart';
import '../theme/app_theme.dart';
import 'nuevo_checklist.dart';
import 'registrar_gasto.dart';
import 'registrar_tanqueo.dart';
import 'sincronizacion.dart';

class ConductorHome extends StatefulWidget {
  const ConductorHome({super.key});

  @override
  State<ConductorHome> createState() => _ConductorHomeState();
}

class _ConductorHomeState extends State<ConductorHome> {
  int  _tabIndex     = 0;
  bool _loadingStats = true;
  int  _statsTotal   = 0;
  int  _statsPctAptos = 0;

  @override
  void initState() {
    super.initState();
    _cargarStats();
  }

  Future<void> _cargarStats() async {
    setState(() => _loadingStats = true);
    try {
      final stats = await OdooService.cargarEstadisticasMes();
      if (!mounted) return;
      setState(() {
        _statsTotal     = stats['total']     ?? 0;
        _statsPctAptos  = stats['pct_aptos'] ?? 100;
        _loadingStats   = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingStats = false);
    }
  }

  Future<void> _sincronizar() async {
    AppHaptics.light();
    try {
      await OdooService.sincronizarVehiculo();
      await _cargarStats();
    } catch (_) {}
  }

  void _navigate(Widget screen, {bool refresh = false}) {
    AppHaptics.medium();
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen))
        .then((_) { if (refresh) _cargarStats(); });
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return '¡Buenos días!';
    if (h < 18) return '¡Buenas tardes!';
    return '¡Buenas noches!';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _homeTab(),
          _placeholderTab(Icons.history_rounded,    'Historial'),
          _placeholderTab(Icons.directions_bus_rounded, 'Vehículo'),
          _placeholderTab(Icons.person_rounded,     'Perfil'),
        ],
      ),
      bottomNavigationBar: _bottomNav(),
    );
  }

  // ── Bottom Nav ────────────────────────────────────────────────────────────

  Widget _bottomNav() {
    const items = [
      (Icons.home_rounded,              'Inicio'),
      (Icons.history_rounded,           'Historial'),
      (Icons.directions_bus_rounded,    'Vehículo'),
      (Icons.person_outline_rounded,    'Perfil'),
    ];
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: items.asMap().entries.map((e) {
              final i       = e.key;
              final icon    = e.value.$1;
              final label   = e.value.$2;
              final active  = _tabIndex == i;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    AppHaptics.light();
                    setState(() => _tabIndex = i);
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon,
                          size: 24,
                          color: active
                              ? AppColors.primary
                              : AppColors.textMuted),
                      const SizedBox(height: 2),
                      Text(label,
                          style: AppTextStyles.label.copyWith(
                            fontSize: 11,
                            color: active
                                ? AppColors.primary
                                : AppColors.textMuted,
                            fontWeight: active
                                ? FontWeight.w700 : FontWeight.w400,
                          )),
                      const SizedBox(height: 2),
                      AnimatedContainer(
                        duration: AppDuration.fast,
                        width:  active ? 6 : 0,
                        height: active ? 6 : 0,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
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

  // ── Placeholder tabs ──────────────────────────────────────────────────────

  Widget _placeholderTab(IconData icon, String label) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.textMuted, size: 48),
          const SizedBox(height: AppSpacing.sm),
          Text(label, style: AppTextStyles.h3),
          const SizedBox(height: AppSpacing.xs),
          Text('Próximamente', style: AppTextStyles.bodySm),
        ],
      ),
    );
  }

  // ── Home tab ──────────────────────────────────────────────────────────────

  Widget _homeTab() {
    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        onRefresh: _sincronizar,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, AppSpacing.md,
                  AppSpacing.md, AppSpacing.sm),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _header(),
                  const SizedBox(height: AppSpacing.md),
                  _statsCard(),
                  const SizedBox(height: AppSpacing.md),
                  _vehicleCard(),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Acciones rápidas', style: AppTextStyles.h2),
                  const SizedBox(height: AppSpacing.sm),
                  _actionGrid(),
                  const SizedBox(height: AppSpacing.md),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────

  Widget _header() {
    final nombre = OdooService.conductorNombre.isNotEmpty
        ? OdooService.conductorNombre.split(' ').first
        : 'Conductor';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$_greeting, $nombre', style: AppTextStyles.h1),
              const SizedBox(height: AppSpacing.xs),
              Text('Todo al día con tu vehículo',
                  style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.textSecondary)),
            ],
          ),
        ),
        // Botón notificaciones / sync
        GestureDetector(
          onTap: () => _navigate(
              const SincronizacionScreen(), refresh: true),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: AppSpacing.tapMin,
                height: AppSpacing.tapMin,
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(Icons.notifications_outlined,
                    color: AppColors.textSecondary, size: 22),
              ),
              // Dot indicador si hay pendientes
              Positioned(
                top: 8, right: 8,
                child: Container(
                  width: 8, height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.cta,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Stats card ────────────────────────────────────────────────────────────

  Widget _statsCard() {
    final aptoColor = _statsPctAptos >= 80
        ? AppColors.success : AppColors.warning;

    final ultCheck = OdooService.vehiculoUltimoChecklist.isNotEmpty
        ? OdooService.vehiculoUltimoChecklist.substring(0, 5)
        : '---';

    return Container(
      padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.md, horizontal: AppSpacing.sm),
      decoration: AppDecorations.card(),
      child: _loadingStats
          ? const Center(
              child: SizedBox(
                height: 64,
                child: Center(
                  child: SizedBox(
                    width: 20, height: 20,
                    child: CircularProgressIndicator(
                        color: AppColors.primary, strokeWidth: 2),
                  ),
                ),
              ),
            )
          : Row(
              children: [
                _statItem(
                  icon: Icons.assignment_outlined,
                  iconColor: AppColors.primary,
                  value: '$_statsTotal',
                  label: 'Checklists\npendientes',
                ),
                _vertDivider(),
                _statItem(
                  icon: Icons.verified_user_outlined,
                  iconColor: aptoColor,
                  value: '$_statsPctAptos%',
                  label: 'Aptos',
                  valueColor: aptoColor,
                ),
                _vertDivider(),
                _statItem(
                  icon: Icons.schedule_rounded,
                  iconColor: AppColors.textMuted,
                  value: ultCheck,
                  label: 'Último\ncheck',
                  valueColor: ultCheck == '---'
                      ? AppColors.textMuted : AppColors.textPrimary,
                ),
              ],
            ),
    );
  }

  Widget _statItem({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
    Color? valueColor,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: AppTextStyles.h2.copyWith(
                color: valueColor ?? AppColors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: AppTextStyles.label,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _vertDivider() {
    return Container(
      width: 1, height: 64,
      color: AppColors.border,
    );
  }

  // ── Vehicle card ──────────────────────────────────────────────────────────

  Widget _vehicleCard() {
    final placa     = OdooService.vehiculoPlaca.isNotEmpty
        ? OdooService.vehiculoPlaca : '---';
    final nombre = OdooService.vehiculoNombre.isNotEmpty
        ? OdooService.vehiculoNombre : 'Sin vehículo';
    final interno   = OdooService.vehiculoNumInterno.isNotEmpty
        ? '#${OdooService.vehiculoNumInterno}' : '';
    final odometro  = OdooService.vehiculoOdometro > 0
        ? '${OdooService.vehiculoOdometro.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},')} km'
        : '--- km';
    final preventivo = OdooService.vehiculoProximoPreventivo.isNotEmpty
        ? OdooService.vehiculoProximoPreventivo : 'Sin fecha definida';
    final diasLabel  = _diasParaPreventivo();
    final diasColor  = diasLabel.startsWith('+')
        ? AppColors.success : AppColors.warning;
    final prevColor  = OdooService.vehiculoProximoPreventivo.isNotEmpty
        ? diasColor : AppColors.warning;

    final estado = OdooService.vehiculoEstado.toLowerCase();
    final Color estadoColor;
    final Color estadoBg;
    final String estadoLabel;
    final IconData estadoIcon;

    if (estado.contains('manten') || estado.contains('fuera')) {
      estadoColor = AppColors.danger; estadoBg = AppColors.dangerBg;
      estadoLabel = 'En mantenimiento'; estadoIcon = Icons.build_rounded;
    } else if (OdooService.vehiculoId == null) {
      estadoColor = AppColors.warning; estadoBg = AppColors.warningBg;
      estadoLabel = 'Sin asignar'; estadoIcon = Icons.warning_rounded;
    } else {
      estadoColor = AppColors.success; estadoBg = AppColors.successBg;
      estadoLabel = 'Operativo'; estadoIcon = Icons.check_circle_rounded;
    }

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: AppDecorations.card(
          borderColor: AppColors.primary.withValues(alpha: 0.25)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Fila placa + estado
          Row(
            children: [
              Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Icon(Icons.directions_bus_rounded,
                    color: Colors.white, size: 28),
              ),
              const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(placa, style: AppTextStyles.h1),
                        if (interno.isNotEmpty) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceAlt,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.sm),
                              border:
                                  Border.all(color: AppColors.border),
                            ),
                            child: Text(interno,
                                style: AppTextStyles.label.copyWith(
                                    color: AppColors.primary)),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(nombre, style: AppTextStyles.bodySm),
                  ],
                ),
              ),
              // Badge estado
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs + 2),
                decoration: BoxDecoration(
                  color: estadoBg,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(
                      color: estadoColor.withValues(alpha: 0.6)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(estadoIcon, color: estadoColor, size: 14),
                    const SizedBox(width: AppSpacing.xs),
                    Text(estadoLabel,
                        style: AppTextStyles.label.copyWith(
                            color: estadoColor,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: AppSpacing.md),

          // Info tiles
          Row(
            children: [
              _infoTile(
                icon: Icons.calendar_today_rounded,
                iconColor: prevColor,
                label: 'PRÓXIMO PREVENTIVO',
                value: preventivo,
                valueColor: prevColor,
              ),
              const SizedBox(width: AppSpacing.sm),
              _infoTile(
                icon: Icons.speed_rounded,
                iconColor: AppColors.success,
                label: 'ODÓMETRO',
                value: odometro,
                valueColor: AppColors.success,
                sub: 'Sincronizado',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoTile({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    required Color valueColor,
    String? sub,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor, size: 14),
                const SizedBox(width: AppSpacing.xs),
                Text(label,
                    style: AppTextStyles.labelCaps.copyWith(fontSize: 9)),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(value,
                style: AppTextStyles.bodyMedium.copyWith(
                    color: valueColor, fontSize: 14),
                overflow: TextOverflow.ellipsis),
            if (sub != null) ...[
              const SizedBox(height: 2),
              Row(
                children: [
                  const Icon(Icons.sync_rounded,
                      color: AppColors.success, size: 11),
                  const SizedBox(width: 3),
                  Text(sub,
                      style: AppTextStyles.label.copyWith(
                          color: AppColors.success, fontSize: 10)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _diasParaPreventivo() {
    final raw = OdooService.vehiculoProximoPreventivo;
    if (raw.isEmpty) return '';
    try {
      final parts = raw.split('/');
      if (parts.length < 3) return '';
      final fecha = DateTime(
          int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
      final diff = fecha.difference(DateTime.now()).inDays;
      return diff >= 0 ? '+$diff días' : '${diff.abs()} días vencido';
    } catch (_) {
      return '';
    }
  }

  // ── Action grid ───────────────────────────────────────────────────────────

  Widget _actionGrid() {
    final actions = [
      _ActionItem(
        icon: Icons.assignment_turned_in_rounded,
        label: 'Nuevo\nChecklist',
        color: AppColors.primary,
        onTap: () => _navigate(const NuevoChecklist(), refresh: true),
      ),
      _ActionItem(
        icon: Icons.local_gas_station_rounded,
        label: 'Registrar\nTanqueo',
        color: AppColors.cta,
        onTap: () => _navigate(const RegistrarTanqueo()),
      ),
      _ActionItem(
        icon: Icons.receipt_long_rounded,
        label: 'Registrar\nGasto',
        color: AppColors.warning,
        onTap: () => _navigate(const RegistrarGasto()),
      ),
      _ActionItem(
        icon: Icons.cloud_sync_rounded,
        label: 'Sincronizar',
        color: AppColors.info,
        onTap: () => _navigate(const SincronizacionScreen(),
            refresh: true),
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: AppSpacing.sm,
      mainAxisSpacing: AppSpacing.sm,
      childAspectRatio: 0.95,
      children: actions.map(_buildActionCard).toList(),
    );
  }

  Widget _buildActionCard(_ActionItem action) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: action.onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Ink(
          decoration: BoxDecoration(
            color: action.color.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
                color: action.color.withValues(alpha: 0.35), width: 1.5),
          ),
          padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.lg, horizontal: AppSpacing.md),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Icono circular grande centrado
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  color: action.color.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(action.icon, color: action.color, size: 34),
              ),
              const SizedBox(height: AppSpacing.md),
              // Label centrado
              Text(
                action.label,
                textAlign: TextAlign.center,
                style: AppTextStyles.h3.copyWith(fontSize: 15),
              ),
              const SizedBox(height: AppSpacing.md),
              // Botón flecha centrado
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: action.color.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: action.color.withValues(alpha: 0.5)),
                ),
                child: Icon(Icons.arrow_forward_rounded,
                    color: action.color, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionItem {
  final IconData  icon;
  final String    label;
  final Color     color;
  final VoidCallback onTap;
  const _ActionItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
}

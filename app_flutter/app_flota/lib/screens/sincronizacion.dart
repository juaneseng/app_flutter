import 'package:flutter/material.dart';

import '../services/user_service.dart';
import '../theme/app_theme.dart';
import '../theme/fleet_palette.dart';
import '../widgets/fleet_form_kit.dart';

class SincronizacionScreen extends StatefulWidget {
  const SincronizacionScreen({super.key});

  @override
  State<SincronizacionScreen> createState() => _SincronizacionScreenState();
}

class _SincronizacionScreenState extends State<SincronizacionScreen> {
  List<Map<String, dynamic>> _pendientes = [];
  List<Map<String, dynamic>> _sincronizados = [];
  bool _cargando = true;
  bool _syncing = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = '';
    });

    try {
      final data = await OdooService.cargarResumenSync();
      if (!mounted) return;
      setState(() {
        _pendientes = List<Map<String, dynamic>>.from(data['pendientes'] ?? []);
        _sincronizados = List<Map<String, dynamic>>.from(
          data['sincronizados'] ?? [],
        );
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = OdooService.parsearError(e);
        _cargando = false;
      });
    }
  }

  Future<void> _sincronizarTodo() async {
    AppHaptics.medium();
    setState(() => _syncing = true);
    try {
      await OdooService.sincronizarVehiculo();
      await _cargar();
      if (!mounted) return;
      AppHaptics.success();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Sincronizacion completada',
            style: FleetText.body.copyWith(
              color: FleetPalette.white,
              fontSize: 15,
            ),
          ),
          backgroundColor: FleetPalette.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      _snack(OdooService.parsearError(e), isError: true);
    } finally {
      if (mounted) {
        setState(() => _syncing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasPendings = _pendientes.isNotEmpty;

    if (_cargando) {
      return Scaffold(
        backgroundColor: FleetPalette.snow,
        body: const Center(
          child: CircularProgressIndicator(color: FleetPalette.blue700),
        ),
      );
    }

    return FleetFormScaffold(
      title: 'Sincronizacion',
      subtitle: 'Revisa la cola, confirma envios y manten Odoo actualizado.',
      icon: Icons.cloud_sync_rounded,
      heroColor: FleetPalette.blue800,
      heroAccent: FleetPalette.blue500,
      onRefresh: _cargar,
      headerTrailing: FleetBadge(
        text: hasPendings ? '${_pendientes.length} pendientes' : 'Todo al dia',
        color: FleetPalette.white,
        background: Colors.white.withValues(alpha: 0.16),
      ),
      headerCard: _summaryCard(),
      bottomBar: FleetActionBar(
        primaryLabel: hasPendings ? 'Sincronizar ahora' : 'Actualizar estado',
        primaryIcon: Icons.sync_rounded,
        primaryColor: FleetPalette.blue700,
        primaryEnabled: !_syncing,
        loading: _syncing,
        onPrimary: _syncing ? null : (hasPendings ? _sincronizarTodo : _cargar),
        onSecondary: () => Navigator.of(context).pop(),
      ),
      children: _error.isNotEmpty
          ? [_errorCard()]
          : [
              FleetSectionCard(
                title: 'Estado actual',
                subtitle: hasPendings
                    ? 'Hay registros esperando envio al servidor.'
                    : 'Los registros del dia ya estan sincronizados.',
                child: _statusCard(),
              ),
              FleetSectionCard(
                title: 'Cola de sincronizacion',
                subtitle:
                    'Movimientos que aun no han sido confirmados en Odoo.',
                trailing: FleetBadge(
                  text: '${_pendientes.length}',
                  color: hasPendings
                      ? FleetPalette.orange
                      : FleetPalette.success,
                  background: hasPendings
                      ? FleetPalette.orangeSoft
                      : FleetPalette.successSoft,
                ),
                child: _pendientes.isEmpty
                    ? _emptyState(
                        icon: Icons.check_circle_rounded,
                        color: FleetPalette.success,
                        title: 'No hay pendientes',
                        body:
                            'Todo lo registrado en este equipo ya fue confirmado.',
                      )
                    : Column(
                        children: _pendientes
                            .map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _recordCard(item, pending: true),
                              ),
                            )
                            .toList(),
                      ),
              ),
              FleetSectionCard(
                title: 'Sincronizados hoy',
                subtitle: 'Ultimos registros enviados correctamente.',
                trailing: FleetBadge(
                  text: '${_sincronizados.length}',
                  color: FleetPalette.blue700,
                  background: FleetPalette.blue100,
                ),
                child: _sincronizados.isEmpty
                    ? _emptyState(
                        icon: Icons.inbox_rounded,
                        color: FleetPalette.muted,
                        title: 'Sin movimientos hoy',
                        body:
                            'Todavia no se han generado registros sincronizados.',
                      )
                    : Column(
                        children: _sincronizados
                            .map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _recordCard(item, pending: false),
                              ),
                            )
                            .toList(),
                      ),
              ),
            ],
    );
  }

  Widget _summaryCard() {
    final hasPendings = _pendientes.isNotEmpty;
    return Container(
      decoration: FleetDecor.whiteCard(),
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Expanded(
            child: FleetStatChip(
              label: 'EN COLA',
              value: '${_pendientes.length}',
              color: hasPendings ? FleetPalette.orange : FleetPalette.success,
              background: hasPendings
                  ? FleetPalette.orangeSoft
                  : FleetPalette.successSoft,
              icon: hasPendings
                  ? Icons.cloud_upload_rounded
                  : Icons.cloud_done_rounded,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FleetStatChip(
              label: 'ENVIADOS HOY',
              value: '${_sincronizados.length}',
              color: FleetPalette.blue700,
              background: FleetPalette.blue100,
              icon: Icons.history_toggle_off_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusCard() {
    final hasPendings = _pendientes.isNotEmpty;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: hasPendings ? FleetPalette.orangeSoft : FleetPalette.successSoft,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: FleetPalette.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              hasPendings
                  ? Icons.schedule_send_rounded
                  : Icons.cloud_done_rounded,
              color: hasPendings ? FleetPalette.orange : FleetPalette.success,
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasPendings ? 'Pendiente de envio' : 'Todo sincronizado',
                  style: FleetText.cardTitle.copyWith(
                    color: hasPendings
                        ? FleetPalette.orange
                        : FleetPalette.success,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hasPendings
                      ? 'Hay ${_pendientes.length} registro${_pendientes.length == 1 ? '' : 's'} listo${_pendientes.length == 1 ? '' : 's'} para enviar.'
                      : 'Los registros del dia ya quedaron confirmados en Odoo.',
                  style: FleetText.bodyMuted.copyWith(fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _recordCard(Map<String, dynamic> item, {required bool pending}) {
    final color = _recordColor(item, pending: pending);
    final detail = item['detalle'] as String? ?? '';
    final uuid = item['uuid'] as String? ?? '--';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: pending ? FleetPalette.orangeSoft : FleetPalette.panel,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: FleetPalette.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              _recordIcon(item['tipo'] as String? ?? ''),
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['titulo'] as String? ?? 'Registro',
                  style: FleetText.body.copyWith(
                    color: FleetPalette.ink,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$uuid · ${_formatHora(item['fecha'] as String? ?? '')}',
                  style: FleetText.caption.copyWith(color: FleetPalette.muted),
                ),
                if (detail.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    detail,
                    style: FleetText.bodyMuted.copyWith(
                      fontSize: 14,
                      color: pending ? color : FleetPalette.muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          FleetBadge(
            text: pending ? 'En cola' : 'Listo',
            color: color,
            background: FleetPalette.white,
          ),
        ],
      ),
    );
  }

  Widget _emptyState({
    required IconData icon,
    required Color color,
    required String title,
    required String body,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: FleetPalette.panel,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: FleetPalette.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 12),
          Text(title, style: FleetText.body),
          const SizedBox(height: 4),
          Text(
            body,
            style: FleetText.bodyMuted.copyWith(fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _errorCard() {
    return FleetSectionCard(
      title: 'No se pudo cargar el resumen',
      subtitle: 'Verifica conexion o intenta nuevamente.',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEEF0),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              color: Color(0xFFDF4D5C),
              size: 30,
            ),
            const SizedBox(height: 10),
            Text(
              _error,
              style: FleetText.bodyMuted.copyWith(fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: 160,
              child: ElevatedButton.icon(
                onPressed: _cargar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: FleetPalette.blue700,
                  foregroundColor: FleetPalette.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  'Reintentar',
                  style: FleetText.body.copyWith(
                    color: FleetPalette.white,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _recordIcon(String tipo) {
    switch (tipo) {
      case 'checklist':
        return Icons.assignment_rounded;
      case 'tanqueo':
        return Icons.local_gas_station_rounded;
      case 'gasto':
        return Icons.receipt_long_rounded;
      default:
        return Icons.circle_rounded;
    }
  }

  Color _recordColor(Map<String, dynamic> item, {required bool pending}) {
    if (pending) return FleetPalette.orange;

    switch (item['tipo'] as String? ?? '') {
      case 'checklist':
        return FleetPalette.blue700;
      case 'tanqueo':
        return FleetPalette.orange;
      case 'gasto':
        return FleetPalette.cyan;
      default:
        return FleetPalette.muted;
    }
  }

  String _formatHora(String dateTime) {
    if (dateTime.isEmpty) return '--';
    try {
      final parts = dateTime.split(' ');
      final date = parts.first.split('-');
      final time = parts.length > 1 ? parts[1].substring(0, 5) : '--:--';
      return '${date[2]}/${date[1]} · $time';
    } catch (_) {
      return dateTime;
    }
  }

  void _snack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: FleetText.body.copyWith(
            color: FleetPalette.white,
            fontSize: 15,
          ),
        ),
        backgroundColor: isError
            ? const Color(0xFFDF4D5C)
            : FleetPalette.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }
}

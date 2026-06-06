import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../services/user_service.dart';
import '../theme/app_theme.dart';
import '../theme/fleet_palette.dart';
import '../widgets/fleet_form_kit.dart';
import '../widgets/photo_picker.dart';
import '../widgets/vehicle_header_card.dart';

class _TipoGasto {
  final String key;
  final String label;
  final IconData icon;
  final String categoria;
  final Color color;

  const _TipoGasto(this.key, this.label, this.icon, this.categoria, this.color);
}

class RegistrarGasto extends StatefulWidget {
  const RegistrarGasto({super.key});

  @override
  State<RegistrarGasto> createState() => _RegistrarGastoState();
}

class _RegistrarGastoState extends State<RegistrarGasto> {
  static const _tipos = [
    _TipoGasto(
      'peaje',
      'Peaje',
      Icons.toll_rounded,
      'operacional',
      FleetPalette.blue700,
    ),
    _TipoGasto(
      'parqueadero',
      'Parqueadero',
      Icons.local_parking_rounded,
      'operacional',
      FleetPalette.blue500,
    ),
    _TipoGasto(
      'lavado',
      'Lavado',
      Icons.local_car_wash_rounded,
      'operacional',
      FleetPalette.cyan,
    ),
    _TipoGasto(
      'combustible',
      'Combustible',
      Icons.local_gas_station_rounded,
      'operacional',
      FleetPalette.orange,
    ),
    _TipoGasto(
      'mantenimiento',
      'Mantenimiento',
      Icons.build_rounded,
      'mantenimiento',
      FleetPalette.gold,
    ),
    _TipoGasto(
      'repuesto',
      'Repuesto',
      Icons.settings_rounded,
      'mantenimiento',
      FleetPalette.gold,
    ),
    _TipoGasto(
      'multa',
      'Multa',
      Icons.gavel_rounded,
      'administrativo',
      Color(0xFFDF4D5C),
    ),
    _TipoGasto(
      'alimentacion',
      'Alimentacion',
      Icons.restaurant_rounded,
      'administrativo',
      FleetPalette.success,
    ),
    _TipoGasto(
      'hospedaje',
      'Hospedaje',
      Icons.hotel_rounded,
      'administrativo',
      FleetPalette.success,
    ),
    _TipoGasto(
      'otro',
      'Otro',
      Icons.more_horiz_rounded,
      'administrativo',
      FleetPalette.muted,
    ),
  ];

  final _valorCtrl = TextEditingController();
  final _cantidadCtrl = TextEditingController();

  String? _tipoSeleccionado;
  bool _isLoading = false;
  Uint8List? _fotoBytes;

  _TipoGasto? get _tipo => _tipoSeleccionado == null
      ? null
      : _tipos.firstWhere((item) => item.key == _tipoSeleccionado);

  @override
  void dispose() {
    _valorCtrl.dispose();
    _cantidadCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tipo = _tipo;
    final accent = tipo?.color ?? FleetPalette.cyan;

    return FleetFormScaffold(
      title: 'Registrar gasto',
      subtitle: 'Captura gastos del viaje con evidencia y clasificacion clara.',
      icon: Icons.receipt_long_rounded,
      heroColor: FleetPalette.cyan,
      heroAccent: const Color(0xFF17A7B7),
      headerCard: VehicleHeaderCard(
        accentColor: accent,
        icon: Icons.receipt_long_rounded,
      ),
      bottomBar: FleetActionBar(
        primaryLabel: 'Guardar gasto',
        primaryIcon: Icons.save_rounded,
        primaryColor: accent,
        primaryEnabled: !_isLoading,
        loading: _isLoading,
        onPrimary: _guardar,
        onSecondary: () => Navigator.of(context).pop(),
      ),
      children: [
        FleetSectionCard(
          title: 'Tipo de gasto',
          subtitle: tipo == null
              ? 'Elige la categoria que mejor representa el movimiento.'
              : 'Categoria activa: ${_categoriaLabel(tipo.categoria)}',
          trailing: tipo == null
              ? null
              : FleetBadge(
                  text: tipo.label,
                  color: tipo.color,
                  background: tipo.color.withValues(alpha: 0.12),
                ),
          child: Column(
            children: [
              _tipoGrid(),
              if (tipo != null) ...[
                const SizedBox(height: 14),
                _tipoSeleccionadoCard(tipo),
              ],
            ],
          ),
        ),
        FleetSectionCard(
          title: 'Detalle economico',
          subtitle: 'Registra el valor y, si aplica, la cantidad asociada.',
          child: Column(
            children: [
              _moneyField(
                controller: _valorCtrl,
                label: 'Valor del gasto',
                hint: '0.00',
                suffix: '\$',
                icon: Icons.attach_money_rounded,
              ),
              const SizedBox(height: 14),
              _moneyField(
                controller: _cantidadCtrl,
                label: 'Cantidad opcional',
                hint: 'Ej: 2, 5.5, 10',
                suffix: 'und',
                icon: Icons.numbers_rounded,
              ),
              const SizedBox(height: 14),
              _infoRowCard(),
            ],
          ),
        ),
        FleetSectionCard(
          title: 'Evidencia',
          subtitle:
              'Adjunta una foto de soporte para dejar el registro completo.',
          child: PhotoPicker(
            photoBytes: _fotoBytes,
            onPick: (source) async {
              final file = await ImagePicker().pickImage(
                source: source,
                imageQuality: 70,
                maxWidth: 1200,
              );
              if (file == null) return;
              final bytes = await file.readAsBytes();
              setState(() => _fotoBytes = bytes);
            },
            onRemove: () => setState(() => _fotoBytes = null),
          ),
        ),
      ],
    );
  }

  Widget _tipoGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _tipos.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.65,
      ),
      itemBuilder: (context, index) {
        final tipo = _tipos[index];
        final selected = _tipoSeleccionado == tipo.key;
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              AppHaptics.light();
              setState(() {
                _tipoSeleccionado = selected ? null : tipo.key;
              });
            },
            borderRadius: BorderRadius.circular(22),
            child: AnimatedContainer(
              duration: AppDuration.fast,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: selected
                    ? tipo.color.withValues(alpha: 0.12)
                    : FleetPalette.panel,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: selected ? tipo.color : FleetPalette.line,
                  width: selected ? 1.6 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: selected
                          ? FleetPalette.white.withValues(alpha: 0.72)
                          : FleetPalette.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(tipo.icon, color: tipo.color, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tipo.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FleetText.body.copyWith(
                            color: FleetPalette.ink,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _categoriaLabel(tipo.categoria),
                          style: FleetText.caption.copyWith(
                            color: FleetPalette.muted,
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
      },
    );
  }

  Widget _tipoSeleccionadoCard(_TipoGasto tipo) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tipo.color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: FleetPalette.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(tipo.icon, color: tipo.color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tipo.label,
                  style: FleetText.body.copyWith(color: tipo.color),
                ),
                const SizedBox(height: 2),
                Text(
                  'Se enviara como gasto ${_categoriaLabel(tipo.categoria).toLowerCase()}.',
                  style: FleetText.bodyMuted.copyWith(fontSize: 14),
                ),
              ],
            ),
          ),
          Icon(Icons.check_circle_rounded, color: tipo.color, size: 22),
        ],
      ),
    );
  }

  Widget _moneyField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String suffix,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FleetFieldLabel(label),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
          ],
          style: FleetText.body.copyWith(color: FleetPalette.ink),
          decoration: fleetInputDecoration(
            hint: hint,
            icon: icon,
            suffix: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                widthFactor: 1,
                child: Text(
                  suffix,
                  style: FleetText.caption.copyWith(color: FleetPalette.muted),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoRowCard() {
    final now = DateTime.now();
    final fecha = _formatDateTime(now);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FleetPalette.panel,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: FleetPalette.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.schedule_rounded,
              color: FleetPalette.cyan,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Momento del registro', style: FleetText.caption),
                const SizedBox(height: 2),
                Text(fecha, style: FleetText.body.copyWith(fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _guardar() async {
    if (_tipoSeleccionado == null) {
      _snack('Selecciona el tipo de gasto', isError: true);
      return;
    }

    final valor = double.tryParse(_valorCtrl.text);
    if (valor == null || valor <= 0) {
      _snack('Ingresa un valor valido', isError: true);
      return;
    }

    AppHaptics.medium();
    setState(() => _isLoading = true);

    try {
      await OdooService.registrarGasto(
        tipoGasto: _tipoSeleccionado!,
        categoria: _tipo!.categoria,
        valor: valor,
        cantidad: double.tryParse(_cantidadCtrl.text),
        urlEvidencia: null,
        fotoBase64: _fotoBytes != null ? base64Encode(_fotoBytes!) : null,
      );
      if (!mounted) return;
      AppHaptics.success();
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gasto de ${_tipo!.label} registrado correctamente',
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
      setState(() => _isLoading = false);
      AppHaptics.error();
      _snack(OdooService.parsearError(e), isError: true);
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

  String _categoriaLabel(String categoria) {
    switch (categoria) {
      case 'operacional':
        return 'Operacional';
      case 'mantenimiento':
        return 'Mantenimiento';
      case 'administrativo':
        return 'Administrativo';
      default:
        return categoria;
    }
  }

  String _formatDateTime(DateTime value) {
    String two(int number) => number.toString().padLeft(2, '0');
    return '${two(value.day)}/${two(value.month)}/${value.year} · ${two(value.hour)}:${two(value.minute)}';
  }
}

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

class RegistrarTanqueo extends StatefulWidget {
  const RegistrarTanqueo({super.key});

  @override
  State<RegistrarTanqueo> createState() => _RegistrarTanqueoState();
}

class _RegistrarTanqueoState extends State<RegistrarTanqueo> {
  final _odometroCtrl = TextEditingController();
  final _kmRecorridosCtrl = TextEditingController();
  final _galonesCtrl = TextEditingController();
  final _precioCtrl = TextEditingController();
  final _refFacturaCtrl = TextEditingController();

  String _tipoCombustible = 'ACPM';
  String _nivelAntes = '1/2';
  bool _tanqueLleno = true;
  bool _isLoading = false;
  Uint8List? _fotoBytes;

  static const _tiposCombustible = ['ACPM', 'Gasolina', 'Gas', 'Electrico'];
  static const _nivelesAntes = ['Vacio', '1/4', '1/2', '3/4', 'Lleno'];

  double get _totalCalculado {
    final galones = double.tryParse(_galonesCtrl.text) ?? 0;
    final precio = double.tryParse(_precioCtrl.text) ?? 0;
    return galones * precio;
  }

  @override
  void dispose() {
    _odometroCtrl.dispose();
    _kmRecorridosCtrl.dispose();
    _galonesCtrl.dispose();
    _precioCtrl.dispose();
    _refFacturaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FleetFormScaffold(
      title: 'Registrar tanqueo',
      subtitle: 'Guarda consumo, costo y evidencia del abastecimiento.',
      icon: Icons.local_gas_station_rounded,
      heroColor: FleetPalette.orange,
      heroAccent: const Color(0xFFFFA238),
      headerCard: const VehicleHeaderCard(
        accentColor: FleetPalette.orange,
        icon: Icons.local_gas_station_rounded,
      ),
      bottomBar: FleetActionBar(
        primaryLabel: 'Guardar tanqueo',
        primaryIcon: Icons.local_gas_station_rounded,
        primaryColor: FleetPalette.orange,
        primaryEnabled: !_isLoading,
        loading: _isLoading,
        onPrimary: _guardar,
        onSecondary: () => Navigator.of(context).pop(),
      ),
      children: [
        FleetSectionCard(
          title: 'Combustible',
          subtitle: 'Selecciona el tipo usado en este abastecimiento.',
          trailing: FleetBadge(
            text: _tipoCombustible,
            color: FleetPalette.orange,
            background: FleetPalette.orangeSoft,
          ),
          child: _combustibleSelector(),
        ),
        FleetSectionCard(
          title: 'Datos del llenado',
          subtitle: 'Captura kilometraje, cantidad y precio por galon.',
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _numField(
                      controller: _odometroCtrl,
                      label: 'Odometro actual',
                      hint: '0',
                      suffix: 'km',
                      icon: Icons.speed_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _numField(
                      controller: _kmRecorridosCtrl,
                      label: 'Km recorridos',
                      hint: '0',
                      suffix: 'km',
                      icon: Icons.route_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _numField(
                      controller: _galonesCtrl,
                      label: 'Galones cargados',
                      hint: '0.00',
                      suffix: 'Gal',
                      icon: Icons.water_drop_rounded,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _numField(
                      controller: _precioCtrl,
                      label: 'Precio por galon',
                      hint: '0.00',
                      suffix: '\$',
                      icon: Icons.attach_money_rounded,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _totalCard(),
            ],
          ),
        ),
        FleetSectionCard(
          title: 'Nivel del tanque',
          subtitle: 'Deja claro como estaba y como quedo el tanque.',
          child: Column(
            children: [
              _nivelAntesSelector(),
              const SizedBox(height: 14),
              _tanqueLlenoToggle(),
            ],
          ),
        ),
        FleetSectionCard(
          title: 'Factura y evidencia',
          subtitle: 'Agrega referencia de factura y una foto de soporte.',
          child: Column(
            children: [
              _textField(
                controller: _refFacturaCtrl,
                label: 'Referencia de factura',
                hint: 'Ej: FAC-001234',
                icon: Icons.receipt_long_rounded,
              ),
              const SizedBox(height: 14),
              PhotoPicker(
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
            ],
          ),
        ),
      ],
    );
  }

  Widget _combustibleSelector() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _tiposCombustible.map((tipo) {
        final selected = _tipoCombustible == tipo;
        return ChoiceChip(
          label: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Text(
              tipo,
              style: FleetText.body.copyWith(
                color: selected ? FleetPalette.white : FleetPalette.ink,
                fontSize: 15,
              ),
            ),
          ),
          selected: selected,
          onSelected: (_) {
            AppHaptics.light();
            setState(() => _tipoCombustible = tipo);
          },
          selectedColor: FleetPalette.orange,
          backgroundColor: FleetPalette.panel,
          side: BorderSide(
            color: selected ? FleetPalette.orange : FleetPalette.line,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        );
      }).toList(),
    );
  }

  Widget _nivelAntesSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FleetFieldLabel('Nivel antes del llenado'),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _nivelesAntes.map((nivel) {
            final selected = _nivelAntes == nivel;
            return ChoiceChip(
              label: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Text(
                  nivel,
                  style: FleetText.body.copyWith(
                    color: selected ? FleetPalette.white : FleetPalette.ink,
                    fontSize: 14,
                  ),
                ),
              ),
              selected: selected,
              onSelected: (_) {
                AppHaptics.light();
                setState(() => _nivelAntes = nivel);
              },
              selectedColor: FleetPalette.success,
              backgroundColor: FleetPalette.panel,
              side: BorderSide(
                color: selected ? FleetPalette.success : FleetPalette.line,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _tanqueLlenoToggle() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FleetPalette.panel,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: FleetPalette.successSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.local_gas_station_rounded,
              color: FleetPalette.success,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tanque lleno al finalizar', style: FleetText.body),
                const SizedBox(height: 2),
                Text(
                  'Activalo si despues del tanqueo quedo completamente abastecido.',
                  style: FleetText.bodyMuted.copyWith(fontSize: 14),
                ),
              ],
            ),
          ),
          Switch(
            value: _tanqueLleno,
            activeThumbColor: FleetPalette.white,
            activeTrackColor: FleetPalette.success,
            inactiveThumbColor: FleetPalette.white,
            inactiveTrackColor: FleetPalette.soft.withValues(alpha: 0.45),
            onChanged: (value) {
              AppHaptics.light();
              setState(() => _tanqueLleno = value);
            },
          ),
        ],
      ),
    );
  }

  Widget _totalCard() {
    final highlighted = _totalCalculado > 0;
    return AnimatedContainer(
      duration: AppDuration.normal,
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlighted ? FleetPalette.successSoft : FleetPalette.panel,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: FleetPalette.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.payments_rounded,
              color: highlighted ? FleetPalette.success : FleetPalette.muted,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Valor total estimado', style: FleetText.caption),
                const SizedBox(height: 2),
                Text(
                  '\$ ${_totalCalculado.toStringAsFixed(2)}',
                  style: FleetText.sectionTitle.copyWith(
                    color: highlighted
                        ? FleetPalette.success
                        : FleetPalette.ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _numField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String suffix,
    required IconData icon,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FleetFieldLabel(label),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: onChanged,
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

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FleetFieldLabel(label),
        TextField(
          controller: controller,
          style: FleetText.body.copyWith(color: FleetPalette.ink),
          decoration: fleetInputDecoration(hint: hint, icon: icon),
        ),
      ],
    );
  }

  Future<void> _guardar() async {
    final galones = double.tryParse(_galonesCtrl.text);
    final precio = double.tryParse(_precioCtrl.text);
    final odometro = double.tryParse(_odometroCtrl.text);

    if (galones == null || precio == null || odometro == null) {
      _snack('Completa odometro, galones y precio', isError: true);
      return;
    }

    AppHaptics.medium();
    setState(() => _isLoading = true);

    try {
      await OdooService.registrarTanqueo(
        odometro: odometro,
        galones: galones,
        precioUnitario: precio,
        tipoCombustible: _tipoCombustible,
        nivelTanqueAntes: _nivelAntes.toLowerCase(),
        tanqueLleno: _tanqueLleno,
        kmRecorridos: double.tryParse(_kmRecorridosCtrl.text),
        refFactura: _refFacturaCtrl.text,
        urlEvidencia: null,
        fotoBase64: _fotoBytes != null ? base64Encode(_fotoBytes!) : null,
      );
      if (!mounted) return;
      AppHaptics.success();
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Tanqueo registrado correctamente',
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
}

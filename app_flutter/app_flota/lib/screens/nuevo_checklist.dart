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

enum ItemRespuesta { pendiente, bien, observacion, malo }

class _CheckItem {
  _CheckItem({
    required this.id,
    required this.nombre,
    required this.criticidad,
    required this.categoriaId,
    required this.categoriaNombre,
  });

  final int id;
  final String nombre;
  final String criticidad;
  final int categoriaId;
  final String categoriaNombre;

  ItemRespuesta respuesta = ItemRespuesta.pendiente;
  String observacion = '';
}

class _CheckCategoria {
  _CheckCategoria({
    required this.id,
    required this.nombre,
    required this.items,
  });

  final int id;
  final String nombre;
  final List<_CheckItem> items;
  bool expandido = true;
}

class NuevoChecklist extends StatefulWidget {
  const NuevoChecklist({super.key});

  @override
  State<NuevoChecklist> createState() => _NuevoChecklistState();
}

class _NuevoChecklistState extends State<NuevoChecklist> {
  final _odometroCtrl = TextEditingController();
  final _notasCtrl = TextEditingController();

  List<_CheckCategoria> _categorias = [];
  bool _cargando = true;
  String _errorCarga = '';
  bool _isLoading = false;
  Uint8List? _fotoBytes;

  List<_CheckItem> get _allItems =>
      _categorias.expand((categoria) => categoria.items).toList();
  int get _totalItems => _allItems.length;
  int get _respondidos => _allItems
      .where((item) => item.respuesta != ItemRespuesta.pendiente)
      .length;
  int get _fallas =>
      _allItems.where((item) => item.respuesta == ItemRespuesta.malo).length;
  int get _observaciones => _allItems
      .where((item) => item.respuesta == ItemRespuesta.observacion)
      .length;
  double get _progreso => _totalItems == 0 ? 0 : _respondidos / _totalItems;

  @override
  void initState() {
    super.initState();
    _cargarItems();
  }

  @override
  void dispose() {
    _odometroCtrl.dispose();
    _notasCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargarItems() async {
    setState(() {
      _cargando = true;
      _errorCarga = '';
    });

    try {
      final data = await OdooService.cargarItemsChecklist();
      final categorias = data.map((categoria) {
        final items = (categoria['items'] as List).map((item) {
          return _CheckItem(
            id: item['id'] as int,
            nombre: item['nombre'] as String,
            criticidad: item['criticidad'] as String,
            categoriaId: item['categoria_id'] as int,
            categoriaNombre: item['categoria_nombre'] as String,
          );
        }).toList();

        return _CheckCategoria(
          id: categoria['categoria_id'] as int,
          nombre: categoria['categoria_nombre'] as String,
          items: items,
        );
      }).toList();

      if (!mounted) return;
      setState(() {
        _categorias = categorias;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorCarga = OdooService.parsearError(e);
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return Scaffold(
        backgroundColor: FleetPalette.snow,
        body: const Center(
          child: CircularProgressIndicator(color: FleetPalette.blue700),
        ),
      );
    }

    final listo = _respondidos == _totalItems && _totalItems > 0;
    final submitColor = _submitColor();

    return FleetFormScaffold(
      title: 'Nuevo checklist',
      subtitle: 'Inspecciona el vehiculo y reporta novedades antes de salir.',
      icon: Icons.assignment_rounded,
      heroColor: FleetPalette.blue900,
      heroAccent: FleetPalette.blue700,
      headerCard: const VehicleHeaderCard(
        accentColor: FleetPalette.blue700,
        icon: Icons.assignment_rounded,
      ),
      headerTrailing: FleetBadge(
        text: '$_respondidos/$_totalItems',
        color: FleetPalette.white,
        background: Colors.white.withValues(alpha: 0.16),
      ),
      bottomBar: FleetActionBar(
        primaryLabel: _submitLabel(listo),
        primaryIcon: listo ? Icons.send_rounded : Icons.lock_rounded,
        primaryColor: submitColor,
        primaryEnabled: listo && !_isLoading,
        loading: _isLoading,
        onPrimary: _enviar,
        onSecondary: () => Navigator.of(context).pop(),
      ),
      children: _errorCarga.isNotEmpty
          ? [_errorCard()]
          : [
              FleetSectionCard(
                title: 'Progreso del checklist',
                subtitle:
                    'Completa todos los puntos antes de enviar el reporte.',
                trailing: FleetBadge(
                  text: '${(_progreso * 100).round()}%',
                  color: FleetPalette.blue700,
                  background: FleetPalette.blue100,
                ),
                child: _progressSection(),
              ),
              FleetSectionCard(
                title: 'Datos base',
                subtitle:
                    'Registra la lectura actual antes de empezar la revision.',
                child: Column(
                  children: [
                    _odometroField(),
                    const SizedBox(height: 14),
                    _fechaInfoCard(),
                  ],
                ),
              ),
              if (_categorias.isEmpty)
                FleetSectionCard(
                  title: 'Items del checklist',
                  subtitle: 'No hay elementos configurados para este vehiculo.',
                  child: _emptyCategoriasMsg(),
                )
              else
                ..._categorias.map(_buildCategoriaCard),
              FleetSectionCard(
                title: 'Notas y evidencia',
                subtitle:
                    'Adjunta comentarios generales y una foto si hace falta.',
                child: Column(
                  children: [
                    _notasGeneralesField(),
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
              _resultPreviewCard(listo),
            ],
    );
  }

  Widget _progressSection() {
    final progressColor = _fallas > 0
        ? const Color(0xFFDF4D5C)
        : _observaciones > 0
        ? FleetPalette.orange
        : FleetPalette.success;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: _progreso,
            minHeight: 10,
            backgroundColor: FleetPalette.panel,
            valueColor: AlwaysStoppedAnimation(progressColor),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FleetStatChip(
                label: 'RESPONDIDOS',
                value: '$_respondidos de $_totalItems',
                color: FleetPalette.blue700,
                background: FleetPalette.blue100,
                icon: Icons.checklist_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FleetStatChip(
                label: 'OBSERVACIONES',
                value: '$_observaciones',
                color: FleetPalette.orange,
                background: FleetPalette.orangeSoft,
                icon: Icons.warning_amber_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        FleetStatChip(
          label: 'FALLAS',
          value: '$_fallas',
          color: const Color(0xFFDF4D5C),
          background: const Color(0xFFFFEEF0),
          icon: Icons.cancel_rounded,
        ),
      ],
    );
  }

  Widget _odometroField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FleetFieldLabel('Odometro actual'),
        TextField(
          controller: _odometroCtrl,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
          ],
          style: FleetText.body.copyWith(color: FleetPalette.ink),
          decoration: fleetInputDecoration(
            hint: 'Lectura actual en km',
            icon: Icons.speed_rounded,
            suffix: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                widthFactor: 1,
                child: Text(
                  'km',
                  style: FleetText.caption.copyWith(color: FleetPalette.muted),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _fechaInfoCard() {
    final now = DateTime.now();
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
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: FleetPalette.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.schedule_rounded,
              color: FleetPalette.blue700,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Fecha del registro', style: FleetText.caption),
                const SizedBox(height: 2),
                Text(_formatDateTime(now), style: FleetText.body),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyCategoriasMsg() {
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
            child: const Icon(
              Icons.assignment_late_rounded,
              color: FleetPalette.muted,
              size: 28,
            ),
          ),
          const SizedBox(height: 12),
          Text('No hay items configurados', style: FleetText.body),
          const SizedBox(height: 4),
          Text(
            'Revisa la configuracion en Odoo para habilitar este checklist.',
            style: FleetText.bodyMuted.copyWith(fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriaCard(_CheckCategoria categoria) {
    final oks = categoria.items
        .where((item) => item.respuesta == ItemRespuesta.bien)
        .length;
    final malos = categoria.items
        .where((item) => item.respuesta == ItemRespuesta.malo)
        .length;
    final obs = categoria.items
        .where((item) => item.respuesta == ItemRespuesta.observacion)
        .length;

    final color = malos > 0
        ? const Color(0xFFDF4D5C)
        : obs > 0
        ? FleetPalette.orange
        : FleetPalette.blue700;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      decoration: FleetDecor.whiteCard(),
      child: Column(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                AppHaptics.light();
                setState(() => categoria.expandido = !categoria.expandido);
              },
              borderRadius: BorderRadius.circular(28),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.fact_check_rounded,
                        color: color,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(categoria.nombre, style: FleetText.cardTitle),
                          const SizedBox(height: 4),
                          Text(
                            '${categoria.items.length} item${categoria.items.length == 1 ? '' : 's'}',
                            style: FleetText.bodyMuted.copyWith(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    if (malos > 0) ...[
                      FleetBadge(
                        text: '$malos falla${malos == 1 ? '' : 's'}',
                        color: const Color(0xFFDF4D5C),
                        background: const Color(0xFFFFEEF0),
                      ),
                      const SizedBox(width: 6),
                    ],
                    if (obs > 0) ...[
                      FleetBadge(
                        text: '$obs obs',
                        color: FleetPalette.orange,
                        background: FleetPalette.orangeSoft,
                      ),
                      const SizedBox(width: 6),
                    ],
                    if (oks > 0 && malos == 0 && obs == 0) ...[
                      FleetBadge(
                        text: '$oks listo${oks == 1 ? '' : 's'}',
                        color: FleetPalette.success,
                        background: FleetPalette.successSoft,
                      ),
                      const SizedBox(width: 6),
                    ],
                    Icon(
                      categoria.expandido
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: FleetPalette.muted,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (categoria.expandido)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
              child: Column(
                children: categoria.items.asMap().entries.map((entry) {
                  return Padding(
                    padding: EdgeInsets.only(top: entry.key == 0 ? 0 : 12),
                    child: _buildItem(entry.value),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildItem(_CheckItem item) {
    final needsObs =
        item.respuesta == ItemRespuesta.malo ||
        item.respuesta == ItemRespuesta.observacion;
    final accent = item.respuesta == ItemRespuesta.malo
        ? const Color(0xFFDF4D5C)
        : item.respuesta == ItemRespuesta.observacion
        ? FleetPalette.orange
        : FleetPalette.blue700;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FleetPalette.panel,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.nombre,
                      style: FleetText.body.copyWith(
                        color: FleetPalette.ink,
                        fontSize: 15,
                      ),
                    ),
                    if (item.criticidad == 'critico' ||
                        item.criticidad == 'alto') ...[
                      const SizedBox(height: 8),
                      _criticidadBadge(item.criticidad),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Wrap(
                spacing: 8,
                children: [
                  _respuestaButton(
                    icon: Icons.check_rounded,
                    active: item.respuesta == ItemRespuesta.bien,
                    activeColor: FleetPalette.success,
                    activeBackground: FleetPalette.successSoft,
                    onTap: () {
                      AppHaptics.light();
                      setState(() {
                        item.respuesta = item.respuesta == ItemRespuesta.bien
                            ? ItemRespuesta.pendiente
                            : ItemRespuesta.bien;
                      });
                    },
                  ),
                  _respuestaButton(
                    icon: Icons.warning_amber_rounded,
                    active: item.respuesta == ItemRespuesta.observacion,
                    activeColor: FleetPalette.orange,
                    activeBackground: FleetPalette.orangeSoft,
                    onTap: () {
                      AppHaptics.light();
                      setState(() {
                        item.respuesta =
                            item.respuesta == ItemRespuesta.observacion
                            ? ItemRespuesta.pendiente
                            : ItemRespuesta.observacion;
                      });
                    },
                  ),
                  _respuestaButton(
                    icon: Icons.close_rounded,
                    active: item.respuesta == ItemRespuesta.malo,
                    activeColor: const Color(0xFFDF4D5C),
                    activeBackground: const Color(0xFFFFEEF0),
                    onTap: () {
                      AppHaptics.medium();
                      setState(() {
                        item.respuesta = item.respuesta == ItemRespuesta.malo
                            ? ItemRespuesta.pendiente
                            : ItemRespuesta.malo;
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
          AnimatedSize(
            duration: AppDuration.normal,
            curve: Curves.easeOutCubic,
            child: needsObs
                ? Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: TextFormField(
                      initialValue: item.observacion,
                      onChanged: (value) => item.observacion = value,
                      style: FleetText.body.copyWith(
                        color: FleetPalette.ink,
                        fontSize: 14,
                      ),
                      decoration:
                          fleetInputDecoration(
                            hint: item.respuesta == ItemRespuesta.malo
                                ? 'Describe la falla encontrada'
                                : 'Describe la observacion encontrada',
                            icon: item.respuesta == ItemRespuesta.malo
                                ? Icons.build_circle_outlined
                                : Icons.edit_note_rounded,
                          ).copyWith(
                            filled: true,
                            fillColor: accent.withValues(alpha: 0.08),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide(color: accent, width: 1.6),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide(
                                color: accent.withValues(alpha: 0.28),
                              ),
                            ),
                          ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _respuestaButton({
    required IconData icon,
    required bool active,
    required Color activeColor,
    required Color activeBackground,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: AppDuration.fast,
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: active ? activeBackground : FleetPalette.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: active ? activeColor : FleetPalette.line,
              width: active ? 1.4 : 1,
            ),
          ),
          child: Icon(
            icon,
            color: active ? activeColor : FleetPalette.muted,
            size: 22,
          ),
        ),
      ),
    );
  }

  Widget _criticidadBadge(String criticidad) {
    final critical = criticidad == 'critico';
    final color = critical ? const Color(0xFFDF4D5C) : FleetPalette.orange;
    final background = critical
        ? const Color(0xFFFFEEF0)
        : FleetPalette.orangeSoft;
    final label = critical ? 'Critico' : 'Alto';
    return FleetBadge(text: label, color: color, background: background);
  }

  Widget _notasGeneralesField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FleetFieldLabel('Notas generales'),
        TextField(
          controller: _notasCtrl,
          maxLines: 4,
          style: FleetText.body.copyWith(color: FleetPalette.ink),
          decoration: fleetInputDecoration(
            hint: 'Observaciones generales del vehiculo...',
            icon: Icons.notes_rounded,
          ),
        ),
      ],
    );
  }

  Widget _resultPreviewCard(bool listo) {
    final color = _submitColor();
    final title = !listo
        ? 'Checklist incompleto'
        : _fallas > 0
        ? 'Resultado preliminar: no apto'
        : _observaciones > 0
        ? 'Resultado preliminar: con observaciones'
        : 'Resultado preliminar: apto';

    final description = !listo
        ? 'Responde todos los items para habilitar el envio.'
        : _fallas > 0
        ? 'Hay $_fallas falla${_fallas == 1 ? '' : 's'} que se notificaran al supervisor.'
        : _observaciones > 0
        ? 'Se registraran $_observaciones observacion${_observaciones == 1 ? '' : 'es'} en el reporte.'
        : 'Todo esta listo para enviar un checklist sin novedades.';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(28),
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
              listo
                  ? (_fallas > 0
                        ? Icons.report_problem_rounded
                        : _observaciones > 0
                        ? Icons.warning_amber_rounded
                        : Icons.verified_rounded)
                  : Icons.pending_actions_rounded,
              color: color,
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: FleetText.cardTitle.copyWith(color: color)),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: FleetText.bodyMuted.copyWith(fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorCard() {
    return FleetSectionCard(
      title: 'No se pudieron cargar los items',
      subtitle: 'Intenta nuevamente para continuar con la inspeccion.',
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
              _errorCarga,
              style: FleetText.bodyMuted.copyWith(fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: 160,
              child: ElevatedButton.icon(
                onPressed: _cargarItems,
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

  Color _submitColor() {
    if (_fallas > 0) return const Color(0xFFDF4D5C);
    if (_observaciones > 0) return FleetPalette.orange;
    return FleetPalette.success;
  }

  String _submitLabel(bool listo) {
    if (!listo) return 'Completa todos los items';
    if (_fallas > 0) return 'Enviar no apto';
    if (_observaciones > 0) return 'Enviar con obs.';
    return 'Enviar checklist';
  }

  Future<void> _enviar() async {
    final odometro = double.tryParse(_odometroCtrl.text);
    if (odometro == null) {
      _snack('Ingresa la lectura del odometro', isError: true);
      return;
    }

    AppHaptics.medium();
    setState(() => _isLoading = true);

    try {
      final items = _allItems.map((item) {
        return {
          'item_id': item.id,
          'categoria_id': item.categoriaId,
          'categoria_nombre': item.categoriaNombre,
          'nombre': item.nombre,
          'respuesta': item.respuesta == ItemRespuesta.bien
              ? 'bien'
              : item.respuesta == ItemRespuesta.observacion
              ? 'observacion'
              : 'malo',
          'observacion': item.observacion,
        };
      }).toList();

      await OdooService.enviarChecklist(
        items: items,
        odometro: odometro,
        notas: _notasCtrl.text,
        fotoBase64: _fotoBytes != null ? base64Encode(_fotoBytes!) : null,
      );

      if (!mounted) return;
      AppHaptics.success();
      Navigator.of(context).pop();

      final color = _submitColor();
      final message = _fallas > 0
          ? 'Checklist enviado · Vehiculo no apto'
          : _observaciones > 0
          ? 'Checklist enviado · Con observaciones'
          : 'Checklist completado · Vehiculo apto';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: FleetText.body.copyWith(
              color: FleetPalette.white,
              fontSize: 15,
            ),
          ),
          backgroundColor: color,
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

  String _formatDateTime(DateTime value) {
    String two(int number) => number.toString().padLeft(2, '0');
    return '${two(value.day)}/${two(value.month)}/${value.year} · ${two(value.hour)}:${two(value.minute)}';
  }
}

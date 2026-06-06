import 'package:odoo_rpc/odoo_rpc.dart';
import '../config/odoo_config.dart';

class OdooService {
  static OdooClient? _client;

  static int?   conductorUserId;
  static int?   empleadoId;
  static int?   vehiculoId;
  static String conductorNombre            = '';
  static String vehiculoPlaca              = '';
  static String vehiculoNombre             = '';
  static String vehiculoNumInterno         = '';
  static double vehiculoOdometro           = 0;
  static String vehiculoEstado             = '';
  static String vehiculoProximoPreventivo  = '';
  static String vehiculoUltimoChecklist    = '';

  static Future<String?> login(String email, String password) async {
    try {
      _client = OdooClient(OdooConfig.url);
      final session = await _client!.authenticate(OdooConfig.db, email, password);
      conductorUserId = session.userId;
      await _cargarEmpleadoYVehiculo();
      return null;
    } catch (e) {
      return _mensajeError(e);
    }
  }

  static Future<void> _cargarEmpleadoYVehiculo() async {
    final empleados = await _client!.callKw({
      'model': OdooConfig.modelEmpleado,
      'method': 'search_read',
      'args': [
        [['id_SEG_usuario.res_usuario_id', '=', conductorUserId]]
      ],
      'kwargs': {
        'fields': ['id', 'nom_RRHH_empleado'],
        'limit': 1,
      },
    });

    if (empleados is! List || empleados.isEmpty) return;
    empleadoId      = empleados[0]['id'] as int;
    conductorNombre = empleados[0]['nom_RRHH_empleado'] as String? ?? '';

    final asignaciones = await _client!.callKw({
      'model': OdooConfig.modelAsignacion,
      'method': 'search_read',
      'args': [
        [
          ['id_RRHH_empleado', '=', empleadoId],
          ['estado', '=', 'activo'],
        ]
      ],
      'kwargs': {
        'fields': ['id_FLO_vehiculo'],
        'limit': 1,
      },
    });

    if (asignaciones is! List || asignaciones.isEmpty) return;
    final vehiculoRef = asignaciones[0]['id_FLO_vehiculo'];
    if (vehiculoRef is! List) return;
    vehiculoId = vehiculoRef[0] as int;

    final vehiculos = await _client!.callKw({
      'model': OdooConfig.modelVehiculo,
      'method': 'search_read',
      'args': [
        [['id', '=', vehiculoId]]
      ],
      'kwargs': {
        'fields': [
          'placa', 'num_interno', 'marca', 'linea', 'modelo_anio',
          'odometro_actual', 'estado_operativo',
          'fecha_proximo_preventivo', 'fecha_ultimo_checklist',
        ],
        'limit': 1,
      },
    });

    if (vehiculos is List && vehiculos.isNotEmpty) {
      final v = vehiculos[0];
      vehiculoPlaca             = v['placa']            as String? ?? '';
      vehiculoNumInterno        = v['num_interno']       as String? ?? '';
      vehiculoOdometro          = (v['odometro_actual']  as num?)?.toDouble() ?? 0;
      vehiculoEstado            = v['estado_operativo']  as String? ?? '';
      vehiculoProximoPreventivo = _formatFecha(v['fecha_proximo_preventivo']);
      vehiculoUltimoChecklist   = _formatFecha(v['fecha_ultimo_checklist']);
      final marca = v['marca']      as String? ?? '';
      final linea = v['linea']      as String? ?? '';
      final anio  = v['modelo_anio'];
      vehiculoNombre = '$marca $linea${anio != null && anio != false ? ' · $anio' : ''}'.trim();
    }
  }

  static Future<void> sincronizarVehiculo() async {
    await _cargarEmpleadoYVehiculo();
  }

  static Future<Map<String, int>> cargarEstadisticasMes() async {
    final now       = DateTime.now();
    final inicioMes = '${now.year}-${now.month.toString().padLeft(2, '0')}-01 00:00:00';

    final checklists = await _client!.callKw({
      'model': OdooConfig.modelChecklist,
      'method': 'search_read',
      'args': [[
        ['id_RRHH_empleado_conductor', '=', empleadoId],
        ['fecha_hora_checklist', '>=', inicioMes],
      ]],
      'kwargs': {'fields': ['resultado']},
    }) as List;

    final total   = checklists.length;
    final noAptos = checklists.where((c) => c['resultado'] == 'no_apto').length;
    final pctAptos = total == 0 ? 100 : ((total - noAptos) * 100 / total).round();

    return {'total': total, 'pct_aptos': pctAptos};
  }

  static Future<Map<String, List<Map<String, dynamic>>>> cargarResumenSync() async {
    final now = DateTime.now();
    final hoy = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} 00:00:00';

    final pendientes    = <Map<String, dynamic>>[];
    final sincronizados = <Map<String, dynamic>>[];

    void clasificar(Map<String, dynamic> rec) {
      if (rec['estado_sinc'] == 'sincronizado') {
        sincronizados.add(rec);
      } else {
        pendientes.add(rec);
      }
    }

    final checklists = await _client!.callKw({
      'model': OdooConfig.modelChecklist,
      'method': 'search_read',
      'args': [[
        ['id_RRHH_empleado_conductor', '=', empleadoId],
        ['fecha_hora_checklist', '>=', hoy],
      ]],
      'kwargs': {
        'fields': ['id', 'fecha_hora_checklist', 'resultado', 'estado_sincronizacion'],
        'order': 'fecha_hora_checklist desc',
      },
    }) as List;
    for (final c in checklists) {
      clasificar({
        'tipo':        'checklist',
        'titulo':      'Checklist · $vehiculoPlaca',
        'uuid':        'chk-${c['id']}',
        'fecha':       c['fecha_hora_checklist'] as String? ?? '',
        'detalle':     _labelResultado(c['resultado'] as String? ?? ''),
        'estado_sinc': c['estado_sincronizacion'] ?? 'pendiente',
      });
    }

    final tanqueos = await _client!.callKw({
      'model': OdooConfig.modelCombustible,
      'method': 'search_read',
      'args': [[
        ['id_RRHH_empleado_conductor', '=', conductorUserId],
        ['fecha_hora_log', '>=', hoy],
      ]],
      'kwargs': {
        'fields': ['id', 'fecha_hora_log', 'cantidad', 'estado_sincronizacion'],
        'order': 'fecha_hora_log desc',
      },
    }) as List;
    for (final t in tanqueos) {
      final gal = (t['cantidad'] as num?)?.toStringAsFixed(1) ?? '0';
      clasificar({
        'tipo':        'tanqueo',
        'titulo':      'Tanqueo · $vehiculoPlaca',
        'uuid':        'fue-${t['id']}',
        'fecha':       t['fecha_hora_log'] as String? ?? '',
        'detalle':     '$gal gal',
        'estado_sinc': t['estado_sincronizacion'] ?? 'pendiente',
      });
    }

    final gastos = await _client!.callKw({
      'model': OdooConfig.modelGasto,
      'method': 'search_read',
      'args': [[
        ['id_RRHH_empleado_conductor', '=', empleadoId],
        ['fecha_hora_gasto', '>=', hoy],
      ]],
      'kwargs': {
        'fields': ['id', 'fecha_hora_gasto', 'tipo_gasto', 'valor', 'estado_sincronizacion'],
        'order': 'fecha_hora_gasto desc',
      },
    }) as List;
    for (final g in gastos) {
      final valor = (g['valor'] as num?)?.toStringAsFixed(0) ?? '0';
      clasificar({
        'tipo':        'gasto',
        'titulo':      'Gasto · ${_capitalize(g['tipo_gasto'] as String? ?? '')}',
        'uuid':        'gas-${g['id']}',
        'fecha':       g['fecha_hora_gasto'] as String? ?? '',
        'detalle':     '\$$valor',
        'estado_sinc': g['estado_sincronizacion'] ?? 'pendiente',
      });
    }

    pendientes.sort((a, b)    => b['fecha'].compareTo(a['fecha']));
    sincronizados.sort((a, b) => b['fecha'].compareTo(a['fecha']));
    return {'pendientes': pendientes, 'sincronizados': sincronizados};
  }

  static Future<int> registrarTanqueo({
    required double odometro,
    required double galones,
    required double precioUnitario,
    required String tipoCombustible,
    required String nivelTanqueAntes,
    required bool   tanqueLleno,
    double?  kmRecorridos,
    String?  refFactura,
    String?  urlEvidencia,
    String?  fotoBase64,
  }) async {
    final valores = <String, dynamic>{
      'id_FLO_vehiculo':            vehiculoId,
      'id_RRHH_empleado_conductor': conductorUserId,
      'fecha_hora_log':             _formatDatetime(DateTime.now()),
      'odometro':                   odometro,
      'tipo_combustible':           _mapTipoCombustible(tipoCombustible),
      'cantidad':                   galones,
      'precio_unitario':            precioUnitario,
      'valor_total':                galones * precioUnitario,
      'nivel_tanque_antes':         nivelTanqueAntes,
      'nivel_tanque_despues':       tanqueLleno ? 'lleno' : 'parcial',
      'estado_sincronizacion':      'sincronizado',
    };
    if (kmRecorridos != null)                            valores['km_recorridos'] = kmRecorridos;
    if (refFactura != null && refFactura.isNotEmpty)     valores['ref_factura']   = refFactura;
    if (urlEvidencia != null && urlEvidencia.isNotEmpty) valores['url_evidencia'] = urlEvidencia;
    if (fotoBase64 != null)                              valores['foto_evidencia'] = fotoBase64;

    final id = await _client!.callKw({
      'model': OdooConfig.modelCombustible,
      'method': 'create',
      'args': [valores],
      'kwargs': {},
    });
    return id as int;
  }

  static Future<List<Map<String, dynamic>>> cargarItemsChecklist() async {
    final categorias = await _client!.callKw({
      'model': OdooConfig.modelChecklistCategoria,
      'method': 'search_read',
      'args': [[['activo', '=', true]]],
      'kwargs': {
        'fields': ['id', 'nom_categoria', 'secuencia'],
        'order': 'secuencia asc',
      },
    }) as List;

    final items = await _client!.callKw({
      'model': OdooConfig.modelChecklistItem,
      'method': 'search_read',
      'args': [[['activo', '=', true]]],
      'kwargs': {
        'fields': ['id', 'nom_CHK_item', 'id_CHK_categoria', 'criticidad', 'secuencia'],
        'order': 'secuencia asc',
      },
    }) as List;

    final result = <Map<String, dynamic>>[];
    for (final cat in categorias) {
      final catId    = cat['id'] as int;
      final catItems = items.where((i) {
        final ref = i['id_CHK_categoria'];
        return ref is List && ref[0] == catId;
      }).map((i) => {
        'id':               i['id'],
        'nombre':           i['nom_CHK_item'],
        'criticidad':       i['criticidad'] ?? 'bajo',
        'categoria_id':     catId,
        'categoria_nombre': cat['nom_categoria'],
      }).toList();

      if (catItems.isNotEmpty) {
        result.add({
          'categoria_id':    catId,
          'categoria_nombre': cat['nom_categoria'],
          'items':           catItems,
        });
      }
    }

    final sinCat = items.where((i) {
      final ref = i['id_CHK_categoria'];
      return ref == false || ref == null;
    }).toList();
    if (sinCat.isNotEmpty) {
      result.add({
        'categoria_id':    0,
        'categoria_nombre': 'General',
        'items': sinCat.map((i) => {
          'id':               i['id'],
          'nombre':           i['nom_CHK_item'],
          'criticidad':       i['criticidad'] ?? 'bajo',
          'categoria_id':     0,
          'categoria_nombre': 'General',
        }).toList(),
      });
    }
    return result;
  }

  static Future<int> enviarChecklist({
    required List<Map<String, dynamic>> items,
    required double odometro,
    String? notas,
    String? fotoBase64,
  }) async {
    final cantOk      = items.where((i) => i['respuesta'] == 'bien').length;
    final cantFallas  = items.where((i) => i['respuesta'] == 'malo').length;
    final cantAlertas = items.where((i) => i['respuesta'] == 'observacion').length;

    final String resultado;
    if (cantFallas > 0) {
      resultado = 'no_apto';
    } else if (cantAlertas > 0) {
      resultado = 'con_observacion';
    } else {
      resultado = 'apto';
    }

    final vals = <String, dynamic>{
      'id_FLO_vehiculo':            vehiculoId,
      'id_RRHH_empleado_conductor': empleadoId,
      'fecha_hora_checklist':       _formatDatetime(DateTime.now()),
      'odometro':                   odometro,
      'resultado':                  resultado,
      'cantidad_ok':                cantOk,
      'cantidad_fallas_criticas':   cantFallas,
      'cantidad_alertas':           cantAlertas,
      'estado_sincronizacion':      'sincronizado',
    };
    if (notas != null && notas.isNotEmpty) vals['notas']                   = notas;
    if (fotoBase64 != null)               vals['foto_evidencia_general']   = fotoBase64;

    final checklistId = await _client!.callKw({
      'model': OdooConfig.modelChecklist,
      'method': 'create',
      'args': [vals],
      'kwargs': {},
    }) as int;

    for (final item in items) {
      final lineaVals = <String, dynamic>{
        'checklist_id': checklistId,
        'nom_categoria': item['categoria_nombre'] ?? '',
        'nom_item':      item['nombre'],
        'respuesta':     item['respuesta'],
      };
      final itemId = item['item_id'];
      final catId  = item['categoria_id'];
      if (itemId != null && itemId != 0) lineaVals['item_id']     = itemId;
      if (catId  != null && catId  != 0) lineaVals['categoria_id'] = catId;
      final obs = item['observacion'] as String? ?? '';
      if (obs.isNotEmpty) lineaVals['observacion'] = obs;

      await _client!.callKw({
        'model': OdooConfig.modelChecklistLinea,
        'method': 'create',
        'args': [lineaVals],
        'kwargs': {},
      });
    }
    return checklistId;
  }

  static Future<int> registrarGasto({
    required String  tipoGasto,
    required String  categoria,
    required double  valor,
    double?  cantidad,
    String?  urlEvidencia,
    String?  fotoBase64,
  }) async {
    final uuid = 'flutter_${DateTime.now().millisecondsSinceEpoch}_${vehiculoId ?? 0}';
    final vals = <String, dynamic>{
      'uuid_local':                 uuid,
      'id_FLO_vehiculo':            vehiculoId,
      'id_RRHH_empleado_conductor': empleadoId,
      'fecha_hora_gasto':           _formatDatetime(DateTime.now()),
      'tipo_gasto':                 tipoGasto,
      'categoria':                  categoria,
      'valor':                      valor,
      'estado_sincronizacion':      'sincronizado',
    };
    if (cantidad != null && cantidad > 0)              vals['cantidad']      = cantidad;
    if (urlEvidencia != null && urlEvidencia.isNotEmpty) vals['url_evidencia'] = urlEvidencia;
    if (fotoBase64 != null)                            vals['foto_evidencia'] = fotoBase64;

    final id = await _client!.callKw({
      'model':  OdooConfig.modelGasto,
      'method': 'create',
      'args':   [vals],
      'kwargs': {},
    });
    return id as int;
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  static String _formatDatetime(DateTime dt) {
    String p(int v) => v.toString().padLeft(2, '0');
    return '${dt.year}-${p(dt.month)}-${p(dt.day)} ${p(dt.hour)}:${p(dt.minute)}:${p(dt.second)}';
  }

  static String _formatFecha(dynamic valor) {
    if (valor == null || valor == false) return '';
    final s = valor.toString();
    if (s.length < 10) return s;
    final parts = s.substring(0, 10).split('-');
    if (parts.length < 3) return s;
    return '${parts[2]}/${parts[1]}/${parts[0]}';
  }

  static String _mapTipoCombustible(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'acpm':      return 'acpm';
      case 'gasolina':  return 'gasolina';
      case 'gas':       return 'gas';
      case 'eléctrico':
      case 'electrico': return 'electrico';
      default:          return 'gasolina';
    }
  }

  static String _labelResultado(String r) {
    switch (r) {
      case 'apto':            return 'Apto';
      case 'con_observacion': return 'Con obs.';
      case 'no_apto':         return 'No apto';
      default:                return r;
    }
  }

  static String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  static String parsearError(Object e) => _mensajeError(e);

  static String _mensajeError(Object e) {
    final msg = e.toString();
    if (msg.contains('Invalid') || msg.contains('Access Denied')) {
      return 'Usuario o contraseña incorrectos';
    }
    if (msg.contains('SocketException') ||
        msg.contains('Connection refused') ||
        msg.contains('Failed to fetch') ||
        msg.contains('ClientFailed') ||
        msg.contains('XMLHttpRequest') ||
        msg.contains('NetworkError')) {
      return 'No se pudo conectar al servidor. Verifica tu conexión.';
    }
    if (msg.contains('ValidationError') || msg.contains('Odoo Server Error')) {
      final matches = RegExp(r'message:\s*([^,{}]+)').allMatches(msg).toList();
      final extracted = matches.isNotEmpty ? (matches.last.group(1)?.trim() ?? '') : '';
      if (extracted.isNotEmpty && extracted != 'Odoo Server Error') return extracted;
      return 'Error en el servidor. Contacta al administrador.';
    }
    return msg.replaceAll('Exception: ', '');
  }
}

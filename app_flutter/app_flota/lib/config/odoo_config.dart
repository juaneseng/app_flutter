class OdooConfig {
  // ── Conexión ──────────────────────────────────────────────────────────────
  static const url = 'http://192.168.1.5:8069';
  static const db  = 'Prueba_fleet';

  // ── Modelos (nombres exactos del módulo odoo_modulo) ─────────────────────
  static const modelCombustible      = 'con.combustible.log';
  static const modelChecklist        = 'chk.lista.vehiculo';
  static const modelChecklistLinea   = 'chk.lista.vehiculo.linea';
  static const modelVehiculo         = 'flo.vehiculo';
  static const modelEmpleado              = 'rrhh.empleado';
  static const modelAsignacion            = 'flo.vehiculo.conductor';
  static const modelChecklistItem         = 'chk.item';
  static const modelChecklistCategoria    = 'chk.categoria';
  static const modelGasto                 = 'gas.vehiculo.gasto';
}

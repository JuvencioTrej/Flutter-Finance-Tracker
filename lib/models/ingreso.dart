class Ingreso {
  final String id;
  final double monto;
  final String descripcion;
  final DateTime fecha;
  final String? cuentaId;

  Ingreso({
    required this.id,
    required this.monto,
    required this.descripcion,
    required this.fecha,
    this.cuentaId,
  });
}

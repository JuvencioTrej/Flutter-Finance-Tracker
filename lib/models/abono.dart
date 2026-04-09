class Abono {
  final String id;
  final double monto;
  final DateTime fecha;
  final String? nota;

  Abono({
    required this.id,
    required this.monto,
    required this.fecha,
    this.nota,
  });
}

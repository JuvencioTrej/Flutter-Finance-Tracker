class Parcialidad {
  final String id;
  final int numero;
  final double monto;
  final DateTime fechaVencimiento;
  bool pagada;
  DateTime? fechaPago;

  Parcialidad({
    required this.id,
    required this.numero,
    required this.monto,
    required this.fechaVencimiento,
    this.pagada = false,
    this.fechaPago,
  });
}

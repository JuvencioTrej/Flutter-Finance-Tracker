import 'abono.dart';
import 'parcialidad.dart';

enum TipoDeuda {
  meDeben,
  yoDebo,
}

extension TipoDeudaExtension on TipoDeuda {
  String get nombre {
    switch (this) {
      case TipoDeuda.meDeben:
        return 'Me deben';
      case TipoDeuda.yoDebo:
        return 'Yo debo';
    }
  }
}

class Deuda {
  final String id;
  final String persona;
  final double montoTotal;
  final TipoDeuda tipo;
  final DateTime fecha;
  final List<Abono> abonos;
  final List<Parcialidad> parcialidades;

  Deuda({
    required this.id,
    required this.persona,
    required this.montoTotal,
    required this.tipo,
    required this.fecha,
    List<Abono>? abonos,
    List<Parcialidad>? parcialidades,
  })  : abonos = abonos ?? [],
        parcialidades = parcialidades ?? [];

  bool get tieneParcialidades => parcialidades.isNotEmpty;

  double get totalAbonado => tieneParcialidades
      ? parcialidades
          .where((p) => p.pagada)
          .fold(0.0, (sum, p) => sum + p.monto)
      : abonos.fold(0.0, (sum, abono) => sum + abono.monto);

  double get saldoPendiente => montoTotal - totalAbonado;

  bool get estaPagada => saldoPendiente <= 0;

  int get parcialidadesPagadas =>
      parcialidades.where((p) => p.pagada).length;
}

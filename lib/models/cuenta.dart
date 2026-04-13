import 'apartado.dart';

enum TipoCuenta {
  efectivo,
  tarjetaDebito,
  tarjetaCredito,
  ahorro,
}

extension TipoCuentaExtension on TipoCuenta {
  String get nombre {
    switch (this) {
      case TipoCuenta.efectivo:
        return 'Efectivo';
      case TipoCuenta.tarjetaDebito:
        return 'Tarjeta de débito';
      case TipoCuenta.tarjetaCredito:
        return 'Tarjeta de crédito';
      case TipoCuenta.ahorro:
        return 'Ahorro';
    }
  }

  String get icono {
    switch (this) {
      case TipoCuenta.efectivo:
        return '💵';
      case TipoCuenta.tarjetaDebito:
        return '💳';
      case TipoCuenta.tarjetaCredito:
        return '💳';
      case TipoCuenta.ahorro:
        return '🐷';
    }
  }
}

/// Iconos representativos de bancos y productos financieros
const iconosDisponibles = [
  '🏦', '💳', '💵', '🏧', '💰', '📊', '🪙', '📱',
  '💎', '🛡️', '📈', '🔒', '💼', '🐷', '👛', '⭐',
];

class Cuenta {
  final String id;
  final String nombre;
  final TipoCuenta tipo;
  final String icono;
  double saldo;
  double saldoDisponible;
  double totalApartado;
  final List<Apartado> apartados;

  Cuenta({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.icono,
    this.saldo = 0.0,
    double? saldoDisponible,
    this.totalApartado = 0.0,
    List<Apartado>? apartados,
  })  : apartados = apartados ?? [],
        saldoDisponible = saldoDisponible ?? (saldo - (apartados?.fold<double>(0.0, (sum, a) => sum + a.saldoApartado) ?? 0.0));

  /// Recalcula saldoDisponible y totalApartado a partir del estado actual.
  void recalcular() {
    totalApartado = apartados.fold(0.0, (sum, a) => sum + a.saldoApartado);
    saldoDisponible = saldo - totalApartado;
  }
}

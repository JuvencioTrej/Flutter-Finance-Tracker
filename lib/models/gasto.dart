enum CategoriaGasto {
  comida,
  transporte,
  entretenimiento,
  salud,
  educacion,
  servicios,
  compras,
  otro,
}

extension CategoriaGastoExtension on CategoriaGasto {
  String get nombre {
    switch (this) {
      case CategoriaGasto.comida:
        return 'Comida';
      case CategoriaGasto.transporte:
        return 'Transporte';
      case CategoriaGasto.entretenimiento:
        return 'Entretenimiento';
      case CategoriaGasto.salud:
        return 'Salud';
      case CategoriaGasto.educacion:
        return 'Educación';
      case CategoriaGasto.servicios:
        return 'Servicios';
      case CategoriaGasto.compras:
        return 'Compras';
      case CategoriaGasto.otro:
        return 'Otro';
    }
  }

  String get icono {
    switch (this) {
      case CategoriaGasto.comida:
        return '🍔';
      case CategoriaGasto.transporte:
        return '🚗';
      case CategoriaGasto.entretenimiento:
        return '🎮';
      case CategoriaGasto.salud:
        return '💊';
      case CategoriaGasto.educacion:
        return '📚';
      case CategoriaGasto.servicios:
        return '💡';
      case CategoriaGasto.compras:
        return '🛒';
      case CategoriaGasto.otro:
        return '📌';
    }
  }
}

class Gasto {
  final String id;
  final double monto;
  final String descripcion;
  final CategoriaGasto categoria;
  final DateTime fecha;
  final String? cuentaId;

  Gasto({
    required this.id,
    required this.monto,
    required this.descripcion,
    required this.categoria,
    required this.fecha,
    this.cuentaId,
  });
}

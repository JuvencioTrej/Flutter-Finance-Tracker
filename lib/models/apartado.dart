class Apartado {
  final String id;
  String nombre;
  double meta;
  double saldoApartado;
  String icono;

  Apartado({
    required this.id,
    required this.nombre,
    this.meta = 0.0,
    this.saldoApartado = 0.0,
    this.icono = '📦',
  });

  double get progreso => meta > 0 ? (saldoApartado / meta).clamp(0.0, 1.0) : 0.0;

  bool get completado => meta > 0 && saldoApartado >= meta;
}

const iconosApartados = [
  '🎯', '🏠', '🚗', '✈️', '🎓', '💊', '🛒', '📱',
  '👶', '🐶', '🎁', '⚽', '🎮', '👗', '🍔', '📦',
  '💍', '🏖️', '🎄', '🔧', '📚', '🎵', '💻', '🏥',
];

import 'package:flutter/foundation.dart';
import '../models/gasto.dart';

class GastosProvider extends ChangeNotifier {
  final List<Gasto> _gastos = [];

  List<Gasto> get gastos => List.unmodifiable(_gastos);

  List<Gasto> get gastosDelMes {
    final ahora = DateTime.now();
    return _gastos
        .where((g) => g.fecha.year == ahora.year && g.fecha.month == ahora.month)
        .toList();
  }

  double get totalDelMes =>
      gastosDelMes.fold(0.0, (sum, g) => sum + g.monto);

  Map<CategoriaGasto, double> get totalPorCategoria {
    final mapa = <CategoriaGasto, double>{};
    for (final g in gastosDelMes) {
      mapa[g.categoria] = (mapa[g.categoria] ?? 0) + g.monto;
    }
    return mapa;
  }

  void agregar(Gasto gasto) {
    _gastos.add(gasto);
    _gastos.sort((a, b) => b.fecha.compareTo(a.fecha));
    notifyListeners();
  }

  void eliminar(String id) {
    _gastos.removeWhere((g) => g.id == id);
    notifyListeners();
  }
}

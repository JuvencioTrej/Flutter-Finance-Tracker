import 'package:flutter/foundation.dart';
import '../models/ingreso.dart';

class IngresosProvider extends ChangeNotifier {
  final List<Ingreso> _ingresos = [];

  List<Ingreso> get ingresos => List.unmodifiable(_ingresos);

  List<Ingreso> get ingresosDelMes {
    final ahora = DateTime.now();
    return _ingresos
        .where((i) => i.fecha.year == ahora.year && i.fecha.month == ahora.month)
        .toList();
  }

  double get totalDelMes =>
      ingresosDelMes.fold(0.0, (sum, i) => sum + i.monto);

  void agregar(Ingreso ingreso) {
    _ingresos.add(ingreso);
    _ingresos.sort((a, b) => b.fecha.compareTo(a.fecha));
    notifyListeners();
  }

  void eliminar(String id) {
    _ingresos.removeWhere((i) => i.id == id);
    notifyListeners();
  }
}

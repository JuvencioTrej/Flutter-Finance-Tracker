import 'package:flutter/foundation.dart';
import '../models/cuenta.dart';

class CuentasProvider extends ChangeNotifier {
  final List<Cuenta> _cuentas = [];

  List<Cuenta> get cuentas => List.unmodifiable(_cuentas);

  Cuenta? buscarPorId(String id) {
    final index = _cuentas.indexWhere((c) => c.id == id);
    return index != -1 ? _cuentas[index] : null;
  }

  void agregar(Cuenta cuenta) {
    _cuentas.add(cuenta);
    notifyListeners();
  }

  void eliminar(String id) {
    _cuentas.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  void actualizarSaldo(String cuentaId, double delta) {
    final index = _cuentas.indexWhere((c) => c.id == cuentaId);
    if (index != -1) {
      _cuentas[index].saldo += delta;
      notifyListeners();
    }
  }
}

import 'package:flutter/foundation.dart';
import '../models/cuenta.dart';
import '../models/apartado.dart';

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

  void actualizar(Cuenta cuenta) {
    final index = _cuentas.indexWhere((c) => c.id == cuenta.id);
    if (index != -1) {
      _cuentas[index] = cuenta;
      notifyListeners();
    }
  }

  void eliminar(String id) {
    _cuentas.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  void actualizarSaldo(String cuentaId, double delta) {
    final index = _cuentas.indexWhere((c) => c.id == cuentaId);
    if (index != -1) {
      _cuentas[index].saldo += delta;
      _cuentas[index].saldoDisponible += delta;
      notifyListeners();
    }
  }

  // ── Apartados ──

  void agregarApartado(String cuentaId, Apartado apartado) {
    final cuenta = buscarPorId(cuentaId);
    if (cuenta != null) {
      cuenta.apartados.add(apartado);
      cuenta.recalcular();
      notifyListeners();
    }
  }

  void eliminarApartado(String cuentaId, String apartadoId) {
    final cuenta = buscarPorId(cuentaId);
    if (cuenta != null) {
      cuenta.apartados.removeWhere((a) => a.id == apartadoId);
      cuenta.recalcular();
      notifyListeners();
    }
  }

  void actualizarApartado(String cuentaId, Apartado apartado) {
    final cuenta = buscarPorId(cuentaId);
    if (cuenta != null) {
      final index = cuenta.apartados.indexWhere((a) => a.id == apartado.id);
      if (index != -1) {
        cuenta.apartados[index] = apartado;
        cuenta.recalcular();
        notifyListeners();
      }
    }
  }

  /// Mueve dinero del saldo disponible de la cuenta al apartado.
  /// Retorna true si la operación fue exitosa.
  bool depositarAApartado(String cuentaId, String apartadoId, double monto) {
    if (monto <= 0) return false;
    final cuenta = buscarPorId(cuentaId);
    if (cuenta == null) return false;
    if (cuenta.saldoDisponible < monto) return false;
    final apartado = cuenta.apartados.cast<Apartado?>().firstWhere(
      (a) => a!.id == apartadoId,
      orElse: () => null,
    );
    if (apartado == null) return false;
    apartado.saldoApartado += monto;
    cuenta.saldoDisponible -= monto;
    cuenta.totalApartado += monto;
    notifyListeners();
    return true;
  }

  /// Mueve dinero del apartado de vuelta al saldo disponible de la cuenta.
  /// Retorna true si la operación fue exitosa.
  bool retirarDeApartado(String cuentaId, String apartadoId, double monto) {
    if (monto <= 0) return false;
    final cuenta = buscarPorId(cuentaId);
    if (cuenta == null) return false;
    final apartado = cuenta.apartados.cast<Apartado?>().firstWhere(
      (a) => a!.id == apartadoId,
      orElse: () => null,
    );
    if (apartado == null) return false;
    if (apartado.saldoApartado < monto) return false;
    apartado.saldoApartado -= monto;
    cuenta.saldoDisponible += monto;
    cuenta.totalApartado -= monto;
    notifyListeners();
    return true;
  }
}

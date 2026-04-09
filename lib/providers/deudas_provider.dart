import 'package:flutter/foundation.dart';
import '../models/deuda.dart';
import '../models/abono.dart';

class DeudasProvider extends ChangeNotifier {
  final List<Deuda> _deudas = [];

  List<Deuda> get deudas => List.unmodifiable(_deudas);

  List<Deuda> get deudasActivas =>
      _deudas.where((d) => !d.estaPagada).toList();

  double get totalMeDeben => _deudas
      .where((d) => d.tipo == TipoDeuda.meDeben && !d.estaPagada)
      .fold(0.0, (sum, d) => sum + d.saldoPendiente);

  double get totalYoDebo => _deudas
      .where((d) => d.tipo == TipoDeuda.yoDebo && !d.estaPagada)
      .fold(0.0, (sum, d) => sum + d.saldoPendiente);

  void agregar(Deuda deuda) {
    _deudas.add(deuda);
    _deudas.sort((a, b) => b.fecha.compareTo(a.fecha));
    notifyListeners();
  }

  void agregarAbono(String deudaId, Abono abono) {
    final index = _deudas.indexWhere((d) => d.id == deudaId);
    if (index != -1) {
      _deudas[index].abonos.add(abono);
      notifyListeners();
    }
  }

  void eliminar(String id) {
    _deudas.removeWhere((d) => d.id == id);
    notifyListeners();
  }

  void marcarParcialidad(String deudaId, String parcialidadId, {required bool pagada}) {
    final dIndex = _deudas.indexWhere((d) => d.id == deudaId);
    if (dIndex == -1) return;
    final pIndex = _deudas[dIndex].parcialidades.indexWhere((p) => p.id == parcialidadId);
    if (pIndex == -1) return;
    _deudas[dIndex].parcialidades[pIndex].pagada = pagada;
    _deudas[dIndex].parcialidades[pIndex].fechaPago = pagada ? DateTime.now() : null;
    notifyListeners();
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/gasto.dart';
import '../providers/gastos_provider.dart';
import '../models/cuenta.dart';
import '../providers/cuentas_provider.dart';
import 'gasto_form.dart';

class GastosScreen extends StatelessWidget {
  const GastosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GastosProvider>();
    final gastos = provider.gastos;
    final formatoMoneda = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gastos'),
        centerTitle: true,
      ),
      body: gastos.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.receipt_long_outlined,
                      size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Sin gastos registrados',
                    style: TextStyle(fontSize: 18, color: Colors.grey[500]),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: gastos.length,
              itemBuilder: (context, index) {
                final gasto = gastos[index];
                return Dismissible(
                  key: Key(gasto.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    color: Colors.red,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    if (gasto.cuentaId != null) {
                      context.read<CuentasProvider>().actualizarSaldo(gasto.cuentaId!, gasto.monto);
                    }
                    provider.eliminar(gasto.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${gasto.descripcion} eliminado')),
                    );
                  },
                  child: ListTile(
                    leading: Text(
                      gasto.categoria.icono,
                      style: const TextStyle(fontSize: 28),
                    ),
                    title: Text(gasto.descripcion),
                    subtitle: Builder(
                      builder: (context) {
                        final cuenta = gasto.cuentaId != null
                            ? context.read<CuentasProvider>().buscarPorId(gasto.cuentaId!)
                            : null;
                        final cuentaStr = cuenta != null ? ' · ${cuenta.icono} ${cuenta.nombre}' : '';
                        return Text(
                          '${gasto.categoria.nombre} · ${DateFormat('dd/MM/yy HH:mm').format(gasto.fecha)}$cuentaStr',
                        );
                      },
                    ),
                    trailing: Text(
                      formatoMoneda.format(gasto.monto),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_gastos',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const GastoForm()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/ingresos_provider.dart';
import '../models/cuenta.dart';
import '../providers/cuentas_provider.dart';
import 'ingreso_form.dart';

class IngresosScreen extends StatelessWidget {
  const IngresosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<IngresosProvider>();
    final ingresos = provider.ingresos;
    final formatoMoneda = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ingresos'),
        centerTitle: true,
      ),
      body: ingresos.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.savings_outlined,
                      size: 64, color: Colors.grey[600]),
                  const SizedBox(height: 16),
                  Text(
                    'Sin ingresos registrados',
                    style: TextStyle(fontSize: 18, color: Colors.grey[500]),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: ingresos.length,
              itemBuilder: (context, index) {
                final ingreso = ingresos[index];
                return Dismissible(
                  key: Key(ingreso.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    color: Colors.red,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    if (ingreso.cuentaId != null) {
                      context.read<CuentasProvider>().actualizarSaldo(ingreso.cuentaId!, -ingreso.monto);
                    }
                    provider.eliminar(ingreso.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text('${ingreso.descripcion} eliminado')),
                    );
                  },
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0x1A4CAF50),
                      child: Icon(Icons.arrow_downward, color: Colors.green),
                    ),
                    title: Text(ingreso.descripcion),
                    subtitle: Builder(
                      builder: (context) {
                        final cuenta = ingreso.cuentaId != null
                            ? context.read<CuentasProvider>().buscarPorId(ingreso.cuentaId!)
                            : null;
                        final cuentaStr = cuenta != null ? ' · ${cuenta.icono} ${cuenta.nombre}' : '';
                        return Text(
                          '${DateFormat('dd/MM/yy HH:mm').format(ingreso.fecha)}$cuentaStr',
                        );
                      },
                    ),
                    trailing: Text(
                      formatoMoneda.format(ingreso.monto),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.green,
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_ingresos',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const IngresoForm()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/cuenta.dart';
import '../providers/cuentas_provider.dart';
import 'cuenta_detail_screen.dart';
import 'cuenta_form.dart';

class CuentasScreen extends StatelessWidget {
  const CuentasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CuentasProvider>();
    final cuentas = provider.cuentas;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cuentas'),
        centerTitle: true,
      ),
      body: cuentas.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.account_balance_wallet_outlined,
                      size: 64, color: Colors.grey[600]),
                  const SizedBox(height: 16),
                  Text(
                    'Sin cuentas registradas',
                    style: TextStyle(fontSize: 18, color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Agrega una cuenta para poder\nasociar tus gastos e ingresos',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: cuentas.length,
              itemBuilder: (context, index) {
                final cuenta = cuentas[index];
                return Dismissible(
                  key: Key(cuenta.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    color: Colors.red,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    provider.eliminar(cuenta.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${cuenta.nombre} eliminada')),
                    );
                  },
                  child: ListTile(
                    leading: Text(
                      cuenta.icono,
                      style: const TextStyle(fontSize: 28),
                    ),
                    title: Text(cuenta.nombre),
                    subtitle: Text(cuenta.tipo.nombre),
                    trailing: Text(
                      '\$${cuenta.saldoDisponible.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: cuenta.saldoDisponible >= 0 ? Colors.green : Colors.red,
                      ),
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              CuentaDetailScreen(cuentaId: cuenta.id),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_cuentas',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CuentaForm()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

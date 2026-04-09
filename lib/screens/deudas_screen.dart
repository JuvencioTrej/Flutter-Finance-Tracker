import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/deudas_provider.dart';
import '../models/deuda.dart';
import 'deuda_form.dart';
import 'deuda_detail_screen.dart';

class DeudasScreen extends StatelessWidget {
  const DeudasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DeudasProvider>();
    final deudas = provider.deudas;
    final formatoMoneda = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deudas'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Resumen Me deben / Yo debo
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: Card(
                    elevation: 0,
                    color: Colors.green.withValues(alpha: 0.1),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.arrow_downward,
                                  color: Colors.green.shade400, size: 18),
                              const SizedBox(width: 6),
                              Text('Me deben',
                                  style: TextStyle(
                                      color: Colors.green.shade400,
                                      fontSize: 13)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              formatoMoneda.format(provider.totalMeDeben),
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade400),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    elevation: 0,
                    color: Colors.orange.withValues(alpha: 0.1),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.arrow_upward,
                                  color: Colors.orange.shade400, size: 18),
                              const SizedBox(width: 6),
                              Text('Yo debo',
                                  style: TextStyle(
                                      color: Colors.orange.shade400,
                                      fontSize: 13)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              formatoMoneda.format(provider.totalYoDebo),
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange.shade400),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Lista o estado vacío
          Expanded(
            child: deudas.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.handshake_outlined,
                            size: 64, color: Colors.grey[600]),
                        const SizedBox(height: 16),
                        Text(
                          'Sin deudas registradas',
                          style:
                              TextStyle(fontSize: 18, color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: deudas.length,
                    itemBuilder: (context, index) {
                      final deuda = deudas[index];
                      final esMeDeben = deuda.tipo == TipoDeuda.meDeben;

                return Dismissible(
                  key: Key(deuda.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    color: Colors.red,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    provider.eliminar(deuda.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text('Deuda con ${deuda.persona} eliminada')),
                    );
                  },
                  child: ListTile(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => DeudaDetailScreen(deudaId: deuda.id),
                        ),
                      );
                    },
                    leading: CircleAvatar(
                      backgroundColor: esMeDeben
                          ? Colors.green.shade50
                          : Colors.orange.shade50,
                      child: Icon(
                        esMeDeben ? Icons.arrow_downward : Icons.arrow_upward,
                        color: esMeDeben ? Colors.green : Colors.orange,
                      ),
                    ),
                    title: Text(deuda.persona),
                    subtitle: Text(
                      '${deuda.tipo.nombre} · ${deuda.estaPagada ? "Pagada" : "Pendiente"}'
                      '${deuda.tieneParcialidades ? " · ${deuda.parcialidadesPagadas}/${deuda.parcialidades.length} cuotas" : ""}',
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatoMoneda.format(deuda.saldoPendiente),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: deuda.estaPagada ? Colors.grey : null,
                          ),
                        ),
                        if (deuda.abonos.isNotEmpty || deuda.tieneParcialidades)
                          Text(
                            'de ${formatoMoneda.format(deuda.montoTotal)}',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[500]),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_deudas',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const DeudaForm()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

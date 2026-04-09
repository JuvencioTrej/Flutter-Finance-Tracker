import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/deudas_provider.dart';
import '../models/deuda.dart';
import 'abono_form.dart';

class DeudaDetailScreen extends StatelessWidget {
  final String deudaId;

  const DeudaDetailScreen({super.key, required this.deudaId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DeudasProvider>();
    final formatoMoneda = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    final deuda = provider.deudas.where((d) => d.id == deudaId).firstOrNull;
    if (deuda == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Deuda no encontrada')),
      );
    }

    final progreso =
        deuda.montoTotal > 0 ? deuda.totalAbonado / deuda.montoTotal : 0.0;
    final esMeDeben = deuda.tipo == TipoDeuda.meDeben;

    return Scaffold(
      appBar: AppBar(
        title: Text(deuda.persona),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Tipo y fecha
          Row(
            children: [
              Chip(
                label: Text(deuda.tipo.nombre),
                avatar: Icon(
                  esMeDeben ? Icons.arrow_downward : Icons.arrow_upward,
                  size: 18,
                ),
              ),
              const Spacer(),
              Text(
                DateFormat('dd/MM/yyyy').format(deuda.fecha),
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Resumen de montos
          Card(
            elevation: 0,
            color: Colors.grey.shade50,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total'),
                      Text(
                        formatoMoneda.format(deuda.montoTotal),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Abonado'),
                      Text(
                        formatoMoneda.format(deuda.totalAbonado),
                        style: TextStyle(color: Colors.green.shade600),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Pendiente',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(
                        formatoMoneda.format(deuda.saldoPendiente),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: deuda.estaPagada
                              ? Colors.green
                              : Colors.red.shade400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: progreso.clamp(0.0, 1.0),
                    backgroundColor: Colors.grey[200],
                    color: deuda.estaPagada ? Colors.green : Colors.deepPurple,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(progreso * 100).toStringAsFixed(0)}% pagado',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Parcialidades o Abonos
          if (deuda.tieneParcialidades) ...[
            Text(
              'Parcialidades (${deuda.parcialidadesPagadas}/${deuda.parcialidades.length})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ...deuda.parcialidades.map(
              (p) {
                final vencida = !p.pagada && p.fechaVencimiento.isBefore(DateTime.now());
                return Card(
                  elevation: 0,
                  color: p.pagada
                      ? Colors.green.withValues(alpha: 0.08)
                      : vencida
                          ? Colors.red.withValues(alpha: 0.08)
                          : null,
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: 16,
                      backgroundColor: p.pagada
                          ? Colors.green
                          : vencida
                              ? Colors.red.shade400
                              : Colors.grey.shade300,
                      child: Text(
                        '${p.numero}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(formatoMoneda.format(p.monto)),
                    subtitle: Text(
                      p.pagada
                          ? 'Pagada el ${DateFormat('dd/MM/yyyy').format(p.fechaPago!)}'
                          : 'Vence: ${DateFormat('dd/MM/yyyy').format(p.fechaVencimiento)}'
                              '${vencida ? ' · Vencida' : ''}',
                    ),
                    trailing: Checkbox(
                      value: p.pagada,
                      onChanged: deuda.estaPagada && !p.pagada
                          ? null
                          : (value) {
                              provider.marcarParcialidad(
                                deuda.id,
                                p.id,
                                pagada: value ?? false,
                              );
                            },
                    ),
                  ),
                );
              },
            ),
          ] else ...[
            Row(
              children: [
                Text(
                  'Abonos (${deuda.abonos.length})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                if (!deuda.estaPagada)
                  TextButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AbonoForm(deudaId: deuda.id),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Agregar'),
                  ),
              ],
            ),
            if (deuda.abonos.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(
                  'Aún no hay abonos',
                  style: TextStyle(color: Colors.grey[500]),
                  textAlign: TextAlign.center,
                ),
              ),
            ...deuda.abonos.reversed.map(
              (abono) => ListTile(
                leading: const Icon(Icons.payments_outlined),
                title: Text(formatoMoneda.format(abono.monto)),
                subtitle: Text(
                  DateFormat('dd/MM/yyyy HH:mm').format(abono.fecha) +
                      (abono.nota != null && abono.nota!.isNotEmpty
                          ? ' · ${abono.nota}'
                          : ''),
                ),
              ),
            ),
          ],
        ],
      ),
      floatingActionButton: deuda.estaPagada || deuda.tieneParcialidades
          ? null
          : FloatingActionButton.extended(
              heroTag: 'fab_abono',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AbonoForm(deudaId: deuda.id),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Registrar abono'),
            ),
    );
  }
}

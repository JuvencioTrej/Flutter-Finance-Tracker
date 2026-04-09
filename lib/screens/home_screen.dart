import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/gastos_provider.dart';
import '../providers/ingresos_provider.dart';
import '../models/gasto.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gastos = context.watch<GastosProvider>();
    final ingresos = context.watch<IngresosProvider>();
    final formatoMoneda = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final mes = DateFormat('MMMM yyyy', 'es').format(DateTime.now());
    final balance = ingresos.totalDelMes - gastos.totalDelMes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Cartera'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Mes actual
          Text(
            mes.substring(0, 1).toUpperCase() + mes.substring(1),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.grey[500],
                ),
          ),
          const SizedBox(height: 12),

          // Tarjetas ingresos y gastos
          Row(
            children: [
              Expanded(
                child: _TarjetaResumen(
                  titulo: 'Ingresos',
                  monto: formatoMoneda.format(ingresos.totalDelMes),
                  color: Colors.green.shade400,
                  icono: Icons.trending_up,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TarjetaResumen(
                  titulo: 'Gastos',
                  monto: formatoMoneda.format(gastos.totalDelMes),
                  color: Colors.red.shade400,
                  icono: Icons.trending_down,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Balance
          _TarjetaResumen(
            titulo: 'Balance del mes',
            monto: '${balance >= 0 ? '+' : ''}${formatoMoneda.format(balance)}',
            color: balance >= 0 ? Colors.green.shade400 : Colors.red.shade400,
            icono: balance >= 0 ? Icons.thumb_up_outlined : Icons.thumb_down_outlined,
          ),
          const SizedBox(height: 24),

          // Gastos por categoría
          if (gastos.totalPorCategoria.isNotEmpty) ...[
            Text(
              'Gastos por categoría',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ...gastos.totalPorCategoria.entries.map(
              (entry) => _FilaCategoria(
                categoria: entry.key,
                monto: formatoMoneda.format(entry.value),
                porcentaje: gastos.totalDelMes > 0
                    ? entry.value / gastos.totalDelMes
                    : 0,
              ),
            ),
          ],

          // Últimos movimientos
          if (gastos.gastosDelMes.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              'Últimos gastos',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ...gastos.gastosDelMes.take(5).map(
                  (g) => ListTile(
                    leading: Text(
                      g.categoria.icono,
                      style: const TextStyle(fontSize: 24),
                    ),
                    title: Text(g.descripcion),
                    subtitle: Text(DateFormat('dd/MM HH:mm').format(g.fecha)),
                    trailing: Text(
                      formatoMoneda.format(g.monto),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red.shade400,
                      ),
                    ),
                  ),
                ),
          ],

          // Estado vacío
          if (gastos.gastos.isEmpty && ingresos.ingresos.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 48),
              child: Column(
                children: [
                  Icon(Icons.account_balance_wallet_outlined,
                      size: 64, color: Colors.grey[600]),
                  const SizedBox(height: 16),
                  Text(
                    'Aún no hay movimientos',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Agrega tu primer ingreso o gasto\ndesde las pestañas de abajo',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TarjetaResumen extends StatelessWidget {
  final String titulo;
  final String monto;
  final Color color;
  final IconData icono;

  const _TarjetaResumen({
    required this.titulo,
    required this.monto,
    required this.color,
    required this.icono,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: color.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icono, color: color, size: 20),
                const SizedBox(width: 8),
                Text(titulo, style: TextStyle(color: color)),
              ],
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                monto,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilaCategoria extends StatelessWidget {
  final CategoriaGasto categoria;
  final String monto;
  final double porcentaje;

  const _FilaCategoria({
    required this.categoria,
    required this.monto,
    required this.porcentaje,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(categoria.icono, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(categoria.nombre),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: porcentaje,
                  backgroundColor: Colors.grey[200],
                  color: Colors.deepPurple,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(monto, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/apartado.dart';
import '../models/cuenta.dart';
import '../providers/cuentas_provider.dart';
import 'cuenta_form.dart';

class CuentaDetailScreen extends StatefulWidget {
  final String cuentaId;

  const CuentaDetailScreen({super.key, required this.cuentaId});

  @override
  State<CuentaDetailScreen> createState() => _CuentaDetailScreenState();
}

class _CuentaDetailScreenState extends State<CuentaDetailScreen> {
  String get cuentaId => widget.cuentaId;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CuentasProvider>();
    final cuenta = provider.buscarPorId(cuentaId);


    if (cuenta == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Cuenta no encontrada')),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          // ── App bar con resumen ──
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          CuentaForm(cuentaExistente: cuenta),
                    ),
                  );
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.primary,
                      colorScheme.primary.withAlpha(180),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 24),
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(50),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(cuenta.icono,
                            style: const TextStyle(fontSize: 30)),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        cuenta.nombre,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        cuenta.tipo.nombre,
                        style: TextStyle(
                          color: Colors.white.withAlpha(200),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Contenido ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  // ── Saldo disponible destacado ──
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: Colors.green.shade200),
                    ),
                    color: Colors.green.shade50,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 20),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.payments_outlined,
                                  size: 18, color: Colors.green.shade700),
                              const SizedBox(width: 6),
                              Text(
                                'Disponible para gastar',
                                style: TextStyle(
                                  color: Colors.green.shade700,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '\$${cuenta.saldoDisponible.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 32,
                              color: cuenta.saldoDisponible >= 0
                                  ? Colors.green.shade700
                                  : Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ── Tarjetas secundarias ──
                  Row(
                    children: [
                      Expanded(
                        child: _SaldoCard(
                          titulo: 'Saldo total',
                          monto: cuenta.saldo,
                          icono: Icons.account_balance_wallet,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SaldoCard(
                          titulo: 'Total apartado',
                          monto: cuenta.totalApartado,
                          icono: Icons.savings_outlined,
                          color: Colors.orange.shade700,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // ── Sección apartados ──
                  Row(
                    children: [
                      Icon(Icons.savings_outlined,
                          size: 20, color: colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Apartados',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const Spacer(),
                      Text(
                        '${cuenta.apartados.length}',
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (cuenta.apartados.isEmpty)
                    Card(
                      elevation: 0,
                      color: Colors.grey[50],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.inbox_outlined,
                                  size: 40, color: Colors.grey[300]),
                              const SizedBox(height: 8),
                              Text(
                                'Sin apartados',
                                style: TextStyle(color: Colors.grey[500]),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Edita la cuenta para agregar apartados',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: Colors.grey[400]),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    ...cuenta.apartados.map((apartado) {
                      final progreso = apartado.progreso;
                      final tieneMeta = apartado.meta > 0;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: Colors.grey.shade200),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color:
                                            colorScheme.secondaryContainer,
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(apartado.icono,
                                          style: const TextStyle(
                                              fontSize: 22)),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            apartado.nombre,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 15,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            tieneMeta
                                                ? 'Meta: \$${apartado.meta.toStringAsFixed(2)}'
                                                : 'Sin meta definida',
                                            style: TextStyle(
                                              color: Colors.grey[500],
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '\$${apartado.saldoApartado.toStringAsFixed(2)}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: colorScheme.primary,
                                          ),
                                        ),
                                        if (tieneMeta)
                                          Text(
                                            '${(progreso * 100).toStringAsFixed(0)}%',
                                            style: TextStyle(
                                              color: apartado.completado
                                                  ? Colors.green
                                                  : Colors.grey[500],
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                                if (tieneMeta) ...[
                                  const SizedBox(height: 12),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: LinearProgressIndicator(
                                      value: progreso,
                                      minHeight: 6,
                                      backgroundColor: Colors.grey[200],
                                      valueColor:
                                          AlwaysStoppedAnimation<Color>(
                                        apartado.completado
                                            ? Colors.green
                                            : colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () => _mostrarDialogoMonto(
                                          context,
                                          cuenta: cuenta,
                                          apartado: apartado,
                                          esDeposito: true,
                                        ),
                                        icon: const Icon(Icons.arrow_downward, size: 16),
                                        label: const Text('Depositar'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.green.shade700,
                                          side: BorderSide(color: Colors.green.shade300),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: apartado.saldoApartado > 0
                                            ? () => _mostrarDialogoMonto(
                                                  context,
                                                  cuenta: cuenta,
                                                  apartado: apartado,
                                                  esDeposito: false,
                                                )
                                            : null,
                                        icon: const Icon(Icons.arrow_upward, size: 16),
                                        label: const Text('Retirar'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.orange.shade700,
                                          side: BorderSide(color: Colors.orange.shade300),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoMonto(
    BuildContext context, {
    required Cuenta cuenta,
    required Apartado apartado,
    required bool esDeposito,
  }) {
    final montoCtrl = TextEditingController();
    final maxMonto = esDeposito ? cuenta.saldoDisponible : apartado.saldoApartado;
    final accion = esDeposito ? 'Depositar' : 'Retirar';
    final color = esDeposito ? Colors.green.shade700 : Colors.orange.shade700;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Theme.of(ctx).colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(apartado.icono,
                        style: const TextStyle(fontSize: 20)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$accion a ${apartado.nombre}',
                          style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          esDeposito
                              ? 'Disponible: \$${cuenta.saldoDisponible.toStringAsFixed(2)}'
                              : 'En apartado: \$${apartado.saldoApartado.toStringAsFixed(2)}',
                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextField(
                controller: montoCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Monto',
                  prefixText: '\$ ',
                  hintText: '0.00',
                  prefixIcon: Icon(
                    esDeposito ? Icons.arrow_downward : Icons.arrow_upward,
                    color: color,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  suffixIcon: TextButton(
                    onPressed: () {
                      montoCtrl.text = maxMonto.toStringAsFixed(2);
                    },
                    child: const Text('Todo'),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    final monto = double.tryParse(montoCtrl.text) ?? 0;
                    if (monto <= 0) return;
                    final provider = context.read<CuentasProvider>();
                    bool ok;
                    if (esDeposito) {
                      ok = provider.depositarAApartado(
                          cuentaId, apartado.id, monto);
                    } else {
                      ok = provider.retirarDeApartado(
                          cuentaId, apartado.id, monto);
                    }
                    Navigator.pop(ctx);
                    if (!ok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(esDeposito
                              ? 'Saldo disponible insuficiente'
                              : 'El apartado no tiene suficiente saldo'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${esDeposito ? 'Depositado' : 'Retirado'} \$${monto.toStringAsFixed(2)} ${esDeposito ? 'a' : 'de'} ${apartado.nombre}',
                          ),
                        ),
                      );
                    }
                  },
                  icon: Icon(esDeposito ? Icons.arrow_downward : Icons.arrow_upward),
                  label: Text(accion),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    backgroundColor: color,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SaldoCard extends StatelessWidget {
  final String titulo;
  final double monto;
  final IconData icono;
  final Color color;
  final double? ancho;

  const _SaldoCard({
    required this.titulo,
    required this.monto,
    required this.icono,
    required this.color,
    this.ancho,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: ancho,
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.grey.shade200),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icono, size: 16, color: color),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      titulo,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '\$${monto.toStringAsFixed(2)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: monto >= 0 ? color : Colors.red,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

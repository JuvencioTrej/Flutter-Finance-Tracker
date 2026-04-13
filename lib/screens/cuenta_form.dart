import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/apartado.dart';
import '../models/cuenta.dart';
import '../providers/cuentas_provider.dart';

class CuentaForm extends StatefulWidget {
  final Cuenta? cuentaExistente;

  const CuentaForm({super.key, this.cuentaExistente});

  @override
  State<CuentaForm> createState() => _CuentaFormState();
}

class _CuentaFormState extends State<CuentaForm> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _saldoController = TextEditingController();
  TipoCuenta _tipo = TipoCuenta.efectivo;
  String _icono = iconosDisponibles.first;
  final List<Apartado> _apartados = [];

  bool get _editando => widget.cuentaExistente != null;

  @override
  void initState() {
    super.initState();
    if (_editando) {
      final c = widget.cuentaExistente!;
      _nombreController.text = c.nombre;
      _saldoController.text = c.saldo == 0 ? '' : c.saldo.toStringAsFixed(2);
      _tipo = c.tipo;
      _icono = c.icono;
      _apartados.addAll(c.apartados);
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _saldoController.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;

    final cuenta = Cuenta(
      id: _editando
          ? widget.cuentaExistente!.id
          : DateTime.now().millisecondsSinceEpoch.toString(),
      nombre: _nombreController.text.trim(),
      tipo: _tipo,
      icono: _icono,
      saldo: double.tryParse(_saldoController.text) ?? 0.0,
      apartados: _apartados,
    );

    final provider = context.read<CuentasProvider>();
    if (_editando) {
      provider.actualizar(cuenta);
    } else {
      provider.agregar(cuenta);
    }
    Navigator.of(context).pop();
  }

  void _agregarApartado() {
    final nombreCtrl = TextEditingController();
    final metaCtrl = TextEditingController();
    String iconoSel = iconosApartados.first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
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
                  Text(
                    'Nuevo apartado',
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Separa dinero dentro de esta cuenta para un objetivo específico.',
                    style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: nombreCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: 'Nombre del apartado',
                      hintText: 'Ej: Renta, Viaje, Emergencias...',
                      prefixIcon: const Icon(Icons.bookmark_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    autofocus: true,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: metaCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Meta (opcional)',
                      prefixText: '\$ ',
                      hintText: '0.00',
                      prefixIcon: const Icon(Icons.flag_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Icono',
                      style: Theme.of(ctx).textTheme.labelLarge),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 46,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: iconosApartados.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 6),
                      itemBuilder: (_, i) {
                        final emoji = iconosApartados[i];
                        final selected = iconoSel == emoji;
                        return GestureDetector(
                          onTap: () =>
                              setModalState(() => iconoSel = emoji),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: selected
                                  ? Theme.of(ctx)
                                      .colorScheme
                                      .primaryContainer
                                  : Colors.grey[100],
                              borderRadius: BorderRadius.circular(10),
                              border: selected
                                  ? Border.all(
                                      color: Theme.of(ctx)
                                          .colorScheme
                                          .primary,
                                      width: 2)
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: Text(emoji,
                                style: const TextStyle(fontSize: 20)),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        if (nombreCtrl.text.trim().isEmpty) return;
                        Navigator.pop(ctx);
                        setState(() {
                          _apartados.add(Apartado(
                            id: DateTime.now()
                                .millisecondsSinceEpoch
                                .toString(),
                            nombre: nombreCtrl.text.trim(),
                            meta: double.tryParse(metaCtrl.text) ?? 0.0,
                            icono: iconoSel,
                          ));
                        });
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Agregar apartado'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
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
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text(_editando ? 'Editar cuenta' : 'Nueva cuenta'),
        centerTitle: true,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          children: [
            // ── Icono selector circular ──
            Center(
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(_icono,
                        style: const TextStyle(fontSize: 36)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Selecciona un icono',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // ── Iconos grid ──
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: iconosDisponibles.map((emoji) {
                    final seleccionado = _icono == emoji;
                    return GestureDetector(
                      onTap: () => setState(() => _icono = emoji),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: seleccionado
                              ? colorScheme.primaryContainer
                              : Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                          border: seleccionado
                              ? Border.all(
                                  color: colorScheme.primary, width: 2)
                              : null,
                        ),
                        alignment: Alignment.center,
                        child:
                            Text(emoji, style: const TextStyle(fontSize: 22)),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ── Nombre ──
            TextFormField(
              controller: _nombreController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Nombre de la cuenta',
                hintText: 'Ej: BBVA, Nu, Efectivo...',
                prefixIcon: const Icon(Icons.account_balance),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Ingresa un nombre';
                }
                return null;
              },
              autofocus: !_editando,
            ),
            const SizedBox(height: 16),

            // ── Saldo inicial ──
            TextFormField(
              controller: _saldoController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: _editando ? 'Saldo' : 'Saldo inicial',
                prefixText: '\$ ',
                hintText: '0.00',
                prefixIcon: const Icon(Icons.attach_money),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Tipo de cuenta ──
            DropdownButtonFormField<TipoCuenta>(
              value: _tipo,
              decoration: InputDecoration(
                labelText: 'Tipo de cuenta',
                prefixIcon: const Icon(Icons.category_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: TipoCuenta.values
                  .map((t) => DropdownMenuItem(
                        value: t,
                        child: Text('${t.icono}  ${t.nombre}'),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _tipo = value);
              },
            ),
            const SizedBox(height: 28),

            // ── Sección de apartados ──
            Row(
              children: [
                Icon(Icons.savings_outlined, size: 20, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Apartados',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _agregarApartado,
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: const Text('Agregar'),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Organiza tu dinero separándolo en espacios dentro de esta cuenta.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 12),
            if (_apartados.isEmpty)
              Card(
                elevation: 0,
                color: Colors.grey[50],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: _agregarApartado,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Column(
                      children: [
                        Icon(Icons.add_circle_outline,
                            size: 36, color: Colors.grey[400]),
                        const SizedBox(height: 8),
                        Text(
                          'Sin apartados aún',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Toca para crear uno',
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
              ...List.generate(_apartados.length, (i) {
                final a = _apartados[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.grey.shade200),
                    ),
                    child: ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(a.icono,
                            style: const TextStyle(fontSize: 20)),
                      ),
                      title: Text(a.nombre,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: a.meta > 0
                          ? Text('Meta: \$${a.meta.toStringAsFixed(2)}')
                          : const Text('Sin meta definida'),
                      trailing: IconButton(
                        icon: Icon(Icons.close, size: 18, color: Colors.grey[400]),
                        onPressed: () {
                          setState(() => _apartados.removeAt(i));
                        },
                      ),
                    ),
                  ),
                );
              }),

            const SizedBox(height: 32),

            // ── Botón guardar ──
            FilledButton.icon(
              onPressed: _guardar,
              icon: const Icon(Icons.check),
              label: Text(_editando ? 'Guardar cambios' : 'Crear cuenta'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/gasto.dart';
import '../providers/gastos_provider.dart';
import '../models/cuenta.dart';
import '../providers/cuentas_provider.dart';

class GastoForm extends StatefulWidget {
  const GastoForm({super.key});

  @override
  State<GastoForm> createState() => _GastoFormState();
}

class _GastoFormState extends State<GastoForm> {
  final _formKey = GlobalKey<FormState>();
  final _montoController = TextEditingController();
  final _descripcionController = TextEditingController();
  CategoriaGasto _categoria = CategoriaGasto.otro;
  String? _cuentaId;

  @override
  void dispose() {
    _montoController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;

    final gasto = Gasto(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      monto: double.parse(_montoController.text),
      descripcion: _descripcionController.text.trim(),
      categoria: _categoria,
      fecha: DateTime.now(),
      cuentaId: _cuentaId,
    );

    context.read<GastosProvider>().agregar(gasto);
    if (_cuentaId != null) {
      context.read<CuentasProvider>().actualizarSaldo(_cuentaId!, -gasto.monto);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo gasto'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Monto
            TextFormField(
              controller: _montoController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Monto',
                prefixText: '\$ ',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return 'Ingresa un monto';
                final monto = double.tryParse(value);
                if (monto == null || monto <= 0) return 'Monto inválido';
                return null;
              },
              autofocus: true,
            ),
            const SizedBox(height: 16),

            // Descripción
            TextFormField(
              controller: _descripcionController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                hintText: 'Ej: Almuerzo, Uber, Netflix...',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Ingresa una descripción';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Categoría
            DropdownButtonFormField<CategoriaGasto>(
              initialValue: _categoria,
              decoration: const InputDecoration(
                labelText: 'Categoría',
                border: OutlineInputBorder(),
              ),
              items: CategoriaGasto.values
                  .map((c) => DropdownMenuItem(
                        value: c,
                        child: Text('${c.icono} ${c.nombre}'),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) _categoria = value;
              },
            ),
            const SizedBox(height: 16),

            // Cuenta
            Builder(
              builder: (context) {
                final cuentas = context.watch<CuentasProvider>().cuentas;
                if (cuentas.isEmpty) return const SizedBox.shrink();
                return DropdownButtonFormField<String>(
                  initialValue: _cuentaId,
                  decoration: const InputDecoration(
                    labelText: 'Cuenta (opcional)',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem<String>(
                      value: null,
                      child: Text('Sin cuenta'),
                    ),
                    ...cuentas.map((c) => DropdownMenuItem(
                          value: c.id,
                          child: Text('${c.icono} ${c.nombre}'),
                        )),
                  ],
                  onChanged: (value) => _cuentaId = value,
                );
              },
            ),
            const SizedBox(height: 24),

            // Botón guardar
            FilledButton.icon(
              onPressed: _guardar,
              icon: const Icon(Icons.save),
              label: const Text('Guardar gasto'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

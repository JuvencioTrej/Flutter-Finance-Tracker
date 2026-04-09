import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/ingreso.dart';
import '../providers/ingresos_provider.dart';
import '../models/cuenta.dart';
import '../providers/cuentas_provider.dart';

class IngresoForm extends StatefulWidget {
  const IngresoForm({super.key});

  @override
  State<IngresoForm> createState() => _IngresoFormState();
}

class _IngresoFormState extends State<IngresoForm> {
  final _formKey = GlobalKey<FormState>();
  final _montoController = TextEditingController();
  final _descripcionController = TextEditingController();
  String? _cuentaId;

  @override
  void dispose() {
    _montoController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;

    final ingreso = Ingreso(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      monto: double.parse(_montoController.text),
      descripcion: _descripcionController.text.trim(),
      fecha: DateTime.now(),
      cuentaId: _cuentaId,
    );

    context.read<IngresosProvider>().agregar(ingreso);
    if (_cuentaId != null) {
      context.read<CuentasProvider>().actualizarSaldo(_cuentaId!, ingreso.monto);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo ingreso'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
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
            TextFormField(
              controller: _descripcionController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                hintText: 'Ej: Salario, Freelance, Venta...',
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
            FilledButton.icon(
              onPressed: _guardar,
              icon: const Icon(Icons.save),
              label: const Text('Guardar ingreso'),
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

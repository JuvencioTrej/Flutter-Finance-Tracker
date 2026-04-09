import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/cuenta.dart';
import '../providers/cuentas_provider.dart';

class CuentaForm extends StatefulWidget {
  const CuentaForm({super.key});

  @override
  State<CuentaForm> createState() => _CuentaFormState();
}

class _CuentaFormState extends State<CuentaForm> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _saldoController = TextEditingController();
  TipoCuenta _tipo = TipoCuenta.efectivo;
  String _icono = iconosDisponibles.first;

  @override
  void dispose() {
    _nombreController.dispose();
    _saldoController.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;

    final cuenta = Cuenta(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nombre: _nombreController.text.trim(),
      tipo: _tipo,
      icono: _icono,
      saldo: double.tryParse(_saldoController.text) ?? 0.0,
    );

    context.read<CuentasProvider>().agregar(cuenta);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva cuenta'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nombreController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nombre de la cuenta',
                hintText: 'Ej: BBVA, Efectivo, Nu...',
                prefixIcon: Icon(Icons.account_balance),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Ingresa un nombre';
                }
                return null;
              },
              autofocus: true,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _saldoController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Saldo inicial',
                prefixText: '\$ ',
                hintText: '0.00',
                prefixIcon: Icon(Icons.attach_money),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Icono',
                border: OutlineInputBorder(),
              ),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: iconosDisponibles.map((emoji) {
                  final seleccionado = _icono == emoji;
                  return GestureDetector(
                    onTap: () => setState(() => _icono = emoji),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: seleccionado
                            ? Theme.of(context).colorScheme.primaryContainer
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: seleccionado
                            ? Border.all(
                                color: Theme.of(context).colorScheme.primary,
                                width: 2,
                              )
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: Text(emoji, style: const TextStyle(fontSize: 22)),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<TipoCuenta>(
              initialValue: _tipo,
              decoration: const InputDecoration(
                labelText: 'Tipo de cuenta',
                border: OutlineInputBorder(),
              ),
              items: TipoCuenta.values
                  .map((t) => DropdownMenuItem(
                        value: t,
                        child: Text('${t.icono} ${t.nombre}'),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) _tipo = value;
              },
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _guardar,
              icon: const Icon(Icons.save),
              label: const Text('Guardar cuenta'),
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

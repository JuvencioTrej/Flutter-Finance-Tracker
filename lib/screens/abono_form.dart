import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/abono.dart';
import '../providers/deudas_provider.dart';

class AbonoForm extends StatefulWidget {
  final String deudaId;

  const AbonoForm({super.key, required this.deudaId});

  @override
  State<AbonoForm> createState() => _AbonoFormState();
}

class _AbonoFormState extends State<AbonoForm> {
  final _formKey = GlobalKey<FormState>();
  final _montoController = TextEditingController();
  final _notaController = TextEditingController();

  @override
  void dispose() {
    _montoController.dispose();
    _notaController.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;

    final abono = Abono(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      monto: double.parse(_montoController.text),
      fecha: DateTime.now(),
      nota: _notaController.text.trim().isEmpty
          ? null
          : _notaController.text.trim(),
    );

    context.read<DeudasProvider>().agregarAbono(widget.deudaId, abono);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar abono'),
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
                labelText: 'Monto del abono',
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
              controller: _notaController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nota (opcional)',
                hintText: 'Ej: Transferencia, Efectivo...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _guardar,
              icon: const Icon(Icons.save),
              label: const Text('Registrar abono'),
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

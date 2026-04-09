import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/deuda.dart';
import '../models/parcialidad.dart';
import '../providers/deudas_provider.dart';

class DeudaForm extends StatefulWidget {
  const DeudaForm({super.key});

  @override
  State<DeudaForm> createState() => _DeudaFormState();
}

class _DeudaFormState extends State<DeudaForm> {
  final _formKey = GlobalKey<FormState>();
  final _personaController = TextEditingController();
  final _montoController = TextEditingController();
  final _numParcialidadesController = TextEditingController();
  final _diasEntreController = TextEditingController(text: '30');
  TipoDeuda _tipo = TipoDeuda.yoDebo;
  bool _conParcialidades = false;
  DateTime _primerPago = DateTime.now();

  @override
  void dispose() {
    _personaController.dispose();
    _montoController.dispose();
    _numParcialidadesController.dispose();
    _diasEntreController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _primerPago,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (fecha != null) {
      setState(() => _primerPago = fecha);
    }
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;

    final montoTotal = double.parse(_montoController.text);
    List<Parcialidad>? parcialidades;

    if (_conParcialidades) {
      final n = int.parse(_numParcialidadesController.text);
      final dias = int.parse(_diasEntreController.text);
      final montoParcialidad = double.parse((montoTotal / n).toStringAsFixed(2));
      parcialidades = List.generate(n, (i) {
        return Parcialidad(
          id: '${DateTime.now().millisecondsSinceEpoch}_$i',
          numero: i + 1,
          monto: i < n - 1
              ? montoParcialidad
              : montoTotal - montoParcialidad * (n - 1),
          fechaVencimiento: _primerPago.add(Duration(days: dias * i)),
        );
      });
    }

    final deuda = Deuda(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      persona: _personaController.text.trim(),
      montoTotal: montoTotal,
      tipo: _tipo,
      fecha: DateTime.now(),
      parcialidades: parcialidades,
    );

    context.read<DeudasProvider>().agregar(deuda);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva deuda'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Tipo de deuda
            SegmentedButton<TipoDeuda>(
              segments: const [
                ButtonSegment(
                  value: TipoDeuda.yoDebo,
                  label: Text('Yo debo'),
                  icon: Icon(Icons.arrow_upward),
                ),
                ButtonSegment(
                  value: TipoDeuda.meDeben,
                  label: Text('Me deben'),
                  icon: Icon(Icons.arrow_downward),
                ),
              ],
              selected: {_tipo},
              onSelectionChanged: (set) => setState(() => _tipo = set.first),
            ),
            const SizedBox(height: 16),

            // Persona
            TextFormField(
              controller: _personaController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Persona',
                hintText: 'Nombre de la persona',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Ingresa el nombre';
                }
                return null;
              },
              autofocus: true,
            ),
            const SizedBox(height: 16),

            // Monto
            TextFormField(
              controller: _montoController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Monto total',
                prefixText: '\$ ',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return 'Ingresa un monto';
                final monto = double.tryParse(value);
                if (monto == null || monto <= 0) return 'Monto inválido';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Parcialidades toggle
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('¿En parcialidades?'),
              subtitle: const Text('Dividir en varios pagos'),
              value: _conParcialidades,
              onChanged: (v) => setState(() => _conParcialidades = v),
            ),

            if (_conParcialidades) ...[
              const SizedBox(height: 8),
              TextFormField(
                controller: _numParcialidadesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Número de parcialidades',
                  prefixIcon: Icon(Icons.format_list_numbered),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (!_conParcialidades) return null;
                  if (value == null || value.isEmpty) return 'Requerido';
                  final n = int.tryParse(value);
                  if (n == null || n < 2) return 'Mínimo 2 parcialidades';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _diasEntreController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Días entre parcialidades',
                  prefixIcon: Icon(Icons.date_range),
                  hintText: '30',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (!_conParcialidades) return null;
                  if (value == null || value.isEmpty) return 'Requerido';
                  final d = int.tryParse(value);
                  if (d == null || d < 1) return 'Mínimo 1 día';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today),
                title: const Text('Fecha del primer pago'),
                subtitle: Text(
                  '${_primerPago.day.toString().padLeft(2, '0')}/'
                  '${_primerPago.month.toString().padLeft(2, '0')}/'
                  '${_primerPago.year}',
                ),
                trailing: TextButton(
                  onPressed: _seleccionarFecha,
                  child: const Text('Cambiar'),
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Botón guardar
            FilledButton.icon(
              onPressed: _guardar,
              icon: const Icon(Icons.save),
              label: const Text('Guardar deuda'),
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

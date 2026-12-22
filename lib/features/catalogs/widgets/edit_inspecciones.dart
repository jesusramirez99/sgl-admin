import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/inspecciones.dart';

Future<Inspecciones?> showEditInspeccionesDialog({
  required BuildContext context,
  required Inspecciones inspeccion,
}) {
  return showDialog<Inspecciones>(
    context: context,
    barrierDismissible: false,
    builder: (context) => EditInspeccionesDialog(inspeccion: inspeccion),
  );
}

class EditInspeccionesDialog extends StatefulWidget {
  const EditInspeccionesDialog({super.key, required this.inspeccion});

  final Inspecciones inspeccion;

  @override
  State<EditInspeccionesDialog> createState() => _EditInspeccionesDialogState();
}

class _EditInspeccionesDialogState extends State<EditInspeccionesDialog> {
  static const _slate = Color(0xFF455560);
  static const _amber = Color(0xFFF29D12);

  final _formKey = GlobalKey<FormState>();
  late final _typeController = TextEditingController(
    text: widget.inspeccion.tipoInspeccion,
  );
  late final _descriptionController = TextEditingController(
    text: widget.inspeccion.descTipoInspeccion,
  );
  late final _targetTimeController = TextEditingController(
    text: widget.inspeccion.tiempoMeta.toString(),
  );

  @override
  void dispose() {
    _typeController.dispose();
    _descriptionController.dispose();
    _targetTimeController.dispose();
    super.dispose();
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Necesitas llenar este campo.';
    }
    return null;
  }

  String? _positiveInteger(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Necesitas llenar este campo.';
    }
    final number = int.tryParse(value.trim());
    if (number == null || number <= 0) {
      return 'Ingresa un número entero mayor a cero.';
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.of(context).pop(
      widget.inspeccion.copyWith(
        tipoInspeccion: _typeController.text.trim(),
        descTipoInspeccion: _descriptionController.text.trim(),
        tiempoMeta: int.parse(_targetTimeController.text.trim()),
        fechaActualizacion: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              color: _slate,
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'EDITAR INSPECCIÓN',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar',
                    onPressed: () => Navigator.of(context).pop(),
                    color: Colors.white,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ColoredBox(
                color: const Color(0xFFF4F4F5),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _typeController,
                          textCapitalization: TextCapitalization.sentences,
                          validator: _required,
                          decoration: const InputDecoration(
                            labelText: 'Tipo de inspección',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: _descriptionController,
                          textCapitalization: TextCapitalization.sentences,
                          validator: _required,
                          decoration: const InputDecoration(
                            labelText: 'Descripción de Tipo de Inspección',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: _targetTimeController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: _positiveInteger,
                          decoration: const InputDecoration(
                            labelText: 'Tiempo meta',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.icon(
                            onPressed: _save,
                            style: FilledButton.styleFrom(
                              backgroundColor: _amber,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(150, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            icon: const Icon(Icons.save_outlined),
                            label: const Text('Guardar cambios'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../models/entregas.dart';

Future<Entregas?> showAddEntregasDialog({required BuildContext context}) {
  return showDialog<Entregas>(
    context: context,
    barrierDismissible: false,
    builder: (context) => const AddEntregasDialog(),
  );
}

class AddEntregasDialog extends StatefulWidget {
  const AddEntregasDialog({super.key});

  @override
  State<AddEntregasDialog> createState() => _AddEntregasDialogState();
}

class _AddEntregasDialogState extends State<AddEntregasDialog> {
  static const _slate = Color(0xFF455560);
  static const _green = Color(0xFF188654);

  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Necesitas llenar este campo.';
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final now = DateTime.now();
    Navigator.of(context).pop(
      Entregas(
        idTipoEntrega: 0,
        descTipoEntrega: _descriptionController.text.trim(),
        activo: '1',
        fechaRegistro: now,
        fechaActualizacion: now,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 420),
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
                      'AGREGAR TIPO DE ENTREGA',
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
                          controller: _descriptionController,
                          textCapitalization: TextCapitalization.sentences,
                          validator: _required,
                          decoration: const InputDecoration(
                            labelText: 'Descripción del tipo de entrega',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.icon(
                            onPressed: _save,
                            style: FilledButton.styleFrom(
                              backgroundColor: _green,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(150, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            icon: const Icon(Icons.save_outlined),
                            label: const Text('Agregar'),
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

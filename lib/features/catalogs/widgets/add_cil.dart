import 'package:flutter/material.dart';

import '../models/cil.dart';

Future<Cil?> showAddCilDialog({required BuildContext context}) {
  return showDialog<Cil>(
    context: context,
    barrierDismissible: false,
    builder: (context) => const AddCilDialog(),
  );
}

class AddCilDialog extends StatefulWidget {
  const AddCilDialog({super.key});

  @override
  State<AddCilDialog> createState() => _AddCilDialogState();
}

class _AddCilDialogState extends State<AddCilDialog> {
  static const _slate = Color(0xFF455560);
  static const _green = Color(0xFF188654);
  //static const _amber = Color(0xFFF29D12);

  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _workplaceController = TextEditingController();

  @override
  void dispose() {
    _idController.dispose();
    _descriptionController.dispose();
    _workplaceController.dispose();
    super.dispose();
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Necesitas llenar este campo.';
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final now = DateTime.now();
    Navigator.of(context).pop(
      Cil(
        idCil: _idController.text.trim(),
        descCil: _descriptionController.text.trim(),
        activo: '1',
        fechaRegistro: now,
        fechaActualizacion: now,
        puestoTrabajo: _workplaceController.text.trim(),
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
                      'AGREGAR CIL',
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
                            labelText: 'Descripcion del CIL',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: _workplaceController,
                          validator: _required,
                          decoration: const InputDecoration(
                            labelText: 'Puesto de trabajo',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: _idController,
                          validator: _required,
                          decoration: const InputDecoration(
                            labelText: 'ID CIL',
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

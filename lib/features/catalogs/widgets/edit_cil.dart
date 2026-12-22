import 'package:flutter/material.dart';

import '../models/cil.dart';

Future<Cil?> showEditCilDialog({
  required BuildContext context,
  required Cil cil,
}) {
  return showDialog<Cil>(
    context: context,
    barrierDismissible: false,
    builder: (context) => EditCilDialog(cil: cil),
  );
}

class EditCilDialog extends StatefulWidget {
  const EditCilDialog({super.key, required this.cil});

  final Cil cil;

  @override
  State<EditCilDialog> createState() => _EditCilDialogState();
}

class _EditCilDialogState extends State<EditCilDialog> {
  static const _slate = Color(0xFF455560);
  static const _amber = Color(0xFFF29D12);

  final _formKey = GlobalKey<FormState>();
  late final _descriptionController = TextEditingController(
    text: widget.cil.descCil,
  );
  late final _workplaceController = TextEditingController(
    text: widget.cil.puestoTrabajo ?? '',
  );

  @override
  void dispose() {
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
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      widget.cil.copyWith(
        descCil: _descriptionController.text.trim(),
        puestoTrabajo: _workplaceController.text.trim(),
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
        constraints: const BoxConstraints(maxWidth: 680, maxHeight: 600),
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
                      'EDITAR CIL',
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
                            labelText: 'Descripción del CIL',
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

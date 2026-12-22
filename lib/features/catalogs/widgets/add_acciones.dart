import 'package:flutter/material.dart';

import '../models/acciones.dart';

Future<Acciones?> showAddAccionesDialog({required BuildContext context}) async {
  final description = await showAccionDescriptionDialog(
    context: context,
    title: 'AGREGAR ACCIÓN',
    buttonLabel: 'Agregar',
    buttonColor: const Color(0xFF188654),
  );
  if (description == null) return null;

  final now = DateTime.now();
  return Acciones(
    idAccion: 0,
    descAccion: description,
    activo: '1',
    fechaRegistro: now,
    fechaActualizacion: now,
  );
}

Future<String?> showAccionDescriptionDialog({
  required BuildContext context,
  required String title,
  required String buttonLabel,
  required Color buttonColor,
  String initialDescription = '',
}) {
  final formKey = GlobalKey<FormState>();
  var description = initialDescription;

  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder:
        (context) => Dialog(
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600, maxHeight: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  color: const Color(0xFF455560),
                  padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: Theme.of(
                            context,
                          ).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Cerrar',
                        onPressed: () => Navigator.pop(context),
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
                        key: formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              initialValue: initialDescription,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: const InputDecoration(
                                labelText: 'Descripción de la acción',
                                border: OutlineInputBorder(),
                              ),
                              validator:
                                  (value) =>
                                      value == null || value.trim().isEmpty
                                          ? 'Necesitas llenar este campo.'
                                          : null,
                              onSaved: (value) => description = value!.trim(),
                            ),
                            const SizedBox(height: 18),
                            Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton.icon(
                                onPressed: () {
                                  final form = formKey.currentState!;
                                  if (!form.validate()) return;
                                  form.save();
                                  Navigator.pop(context, description);
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: buttonColor,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(150, 48),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                icon: const Icon(Icons.save_outlined),
                                label: Text(buttonLabel),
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
        ),
  );
}

import 'package:flutter/material.dart';

import '../models/acciones.dart';
import 'add_acciones.dart';

Future<Acciones?> showEditAccionesDialog({
  required BuildContext context,
  required Acciones accion,
}) async {
  final description = await showAccionDescriptionDialog(
    context: context,
    title: 'EDITAR ACCIÓN',
    buttonLabel: 'Guardar cambios',
    buttonColor: const Color(0xFFF29D12),
    initialDescription: accion.descAccion,
  );
  return description == null ? null : accion.copyWith(descAccion: description);
}

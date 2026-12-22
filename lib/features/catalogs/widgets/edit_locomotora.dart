import 'package:flutter/material.dart';

import '../../login/models/auth_exception.dart';
import '../models/locomotora.dart';
import '../services/locomotoras_service.dart';
import 'selector_opciones.dart';

Future<bool?> showEditLocomotoraDialog({
  required BuildContext context,
  required Locomotora locomotora,
  required Future<Map<int, String>> mantenedores,
  required Future<Map<int, String>> Function() reloadMantenedores,
  LocomotorasService? service,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder:
        (context) => EditLocomotoraDialog(
          locomotora: locomotora,
          mantenedores: mantenedores,
          reloadMantenedores: reloadMantenedores,
          service: service,
        ),
  );
}

class EditLocomotoraDialog extends StatefulWidget {
  const EditLocomotoraDialog({
    super.key,
    required this.locomotora,
    required this.mantenedores,
    required this.reloadMantenedores,
    this.service,
  });

  final Locomotora locomotora;
  final Future<Map<int, String>> mantenedores;
  final Future<Map<int, String>> Function() reloadMantenedores;
  final LocomotorasService? service;

  @override
  State<EditLocomotoraDialog> createState() => _EditLocomotoraDialogState();
}

class _EditLocomotoraDialogState extends State<EditLocomotoraDialog> {
  static const _slate = Color(0xFF455560);
  static const _amber = Color(0xFFF29D12);

  final _formKey = GlobalKey<FormState>();
  late final _descriptionController = TextEditingController(
    text: widget.locomotora.descLoco,
  );
  late final _service = widget.service ?? LocomotorasService();
  late Future<Map<int, String>> _mantenedores = widget.mantenedores;
  late int _mantenedor = widget.locomotora.fkMantenedor;
  bool _saving = false;
  bool _mantenedorError = false;
  String? _saveError;

  @override
  void dispose() {
    _descriptionController.dispose();
    if (widget.service == null) _service.dispose();
    super.dispose();
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Necesitas llenar este campo.';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _saveError = null;
      _mantenedorError = false;
    });
    try {
      final mantenedores = await _mantenedores;
      if (!mounted) return;
      if (!mantenedores.containsKey(_mantenedor)) {
        setState(() => _mantenedorError = true);
        return;
      }
      await _service.updateLocomotora(
        widget.locomotora.copyWith(
          descLoco: _descriptionController.text.trim(),
          fkMantenedor: _mantenedor,
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() => _saveError = error.message);
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          context: ErrorDescription('al editar la locomotora'),
        ),
      );
      if (!mounted) return;
      setState(() => _saveError = 'Ocurrió un error al guardar la locomotora.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_saving,
      child: Dialog(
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
                        'EDITAR LOCOMOTORA',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Cerrar',
                      onPressed:
                          _saving ? null : () => Navigator.of(context).pop(),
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
                                  enabled: !_saving,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  validator: _required,
                                  decoration: const InputDecoration(
                                    labelText: 'Descripción de locomotora',
                                    border: OutlineInputBorder(),
                                  ),
                              ),
                              const SizedBox(height: 18),
                              _buildMantenedor(),
                              if (_saveError != null) ...[
                                const SizedBox(height: 18),
                                Text(
                                    _saveError!,
                                    style: TextStyle(
                                      color:
                                          Theme.of(context).colorScheme.error,
                                    ),
                                ),
                              ],
                              const SizedBox(height: 18),
                              Align(
                                  alignment: Alignment.centerRight,
                                  child: FilledButton.icon(
                                    onPressed: _saving ? null : _save,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: _amber,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(150, 48),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                    icon: const Icon(Icons.save_outlined),
                                    label: Text(
                                      _saving
                                          ? 'Guardando...'
                                          : 'Guardar cambios',
                                    ),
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

  Widget _buildMantenedor() => FutureBuilder<Map<int, String>>(
    future: _mantenedores,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Text('Cargando mantenedores...');
      }
      if (snapshot.hasError) {
        final error = snapshot.error;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              error is AuthException
                  ? error.message
                  : 'Error al consultar mantenedores.',
            ),
            TextButton(
              onPressed:
                  _saving
                      ? null
                      : () {
                        final mantenedores = widget.reloadMantenedores();
                        setState(() {
                          _mantenedores = mantenedores;
                        });
                      },
              child: const Text('Reintentar'),
            ),
          ],
        );
      }
      final mantenedores = snapshot.requireData;
      if (mantenedores.isEmpty) {
        return const Text('No hay mantenedores disponibles.');
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!mantenedores.containsKey(_mantenedor)) ...[
            Text(
              'Mantenedor desconocido: ($_mantenedor). Selecciona uno disponible.',
            ),
            const SizedBox(height: 8),
          ],
          AbsorbPointer(
            absorbing: _saving,
            child: SelectorOpciones<int>(
              label: 'Mantenedor',
              opciones: mantenedores,
              seleccion: {_mantenedor},
              error: _mantenedorError ? 'Selecciona un mantenedor.' : null,
              onChanged:
                  (seleccion) => setState(() {
                    _mantenedor = seleccion.single;
                    _mantenedorError = false;
                  }),
            ),
          ),
        ],
      );
    },
  );
}

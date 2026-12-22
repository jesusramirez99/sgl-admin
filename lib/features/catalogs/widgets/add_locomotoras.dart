import 'package:flutter/material.dart';

import '../../login/models/auth_exception.dart';
import '../services/locomotoras_service.dart';
import 'selector_opciones.dart';

Future<bool?> showAddLocomotorasDialog({
  required BuildContext context,
  required Future<Map<int, String>> mantenedores,
  required Future<Map<int, String>> Function() reloadMantenedores,
  LocomotorasService? service,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder:
        (context) => AddLocomotorasDialog(
          mantenedores: mantenedores,
          reloadMantenedores: reloadMantenedores,
          service: service,
        ),
  );
}

class AddLocomotorasDialog extends StatefulWidget {
  const AddLocomotorasDialog({
    super.key,
    required this.mantenedores,
    required this.reloadMantenedores,
    this.service,
  });

  final Future<Map<int, String>> mantenedores;
  final Future<Map<int, String>> Function() reloadMantenedores;
  final LocomotorasService? service;

  @override
  State<AddLocomotorasDialog> createState() => _AddLocomotorasDialogState();
}

class _AddLocomotorasDialogState extends State<AddLocomotorasDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  late final _service = widget.service ?? LocomotorasService();
  late Future<Map<int, String>> _mantenedores = widget.mantenedores;
  int? _mantenedor;
  bool _saving = false;
  bool _mantenedorError = false;
  String? _saveError;

  @override
  void dispose() {
    _descriptionController.dispose();
    if (widget.service == null) _service.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final validDescription = _formKey.currentState!.validate();
    final mantenedor = _mantenedor;
    setState(() {
      _mantenedorError = mantenedor == null;
      _saveError = null;
    });
    if (!validDescription || mantenedor == null) return;

    setState(() => _saving = true);
    try {
      final mantenedores = await _mantenedores;
      if (!mounted) return;
      if (!mantenedores.containsKey(mantenedor)) {
        setState(() => _mantenedorError = true);
        return;
      }
      await _service.createLocomotora(
        descLoco: _descriptionController.text.trim(),
        fkMantenedor: mantenedor,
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
          context: ErrorDescription('al guardar la locomotora'),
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
          constraints: const BoxConstraints(maxWidth: 680, maxHeight: 700),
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
                        'AGREGAR LOCOMOTORA',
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
                            textCapitalization: TextCapitalization.sentences,
                            validator:
                                (value) =>
                                    value == null || value.trim().isEmpty
                                        ? 'Necesitas llenar este campo.'
                                        : null,
                            decoration: const InputDecoration(
                              labelText: 'Descripción de locomotora',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 18),
                          FutureBuilder<Map<int, String>>(
                            future: _mantenedores,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState !=
                                  ConnectionState.done) {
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
                                      onPressed: () {
                                        final mantenedores =
                                            widget.reloadMantenedores();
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
                                return const Text(
                                  'No hay mantenedores disponibles.',
                                );
                              }
                              final missing =
                                  _mantenedor != null &&
                                  !mantenedores.containsKey(_mantenedor);
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (missing) ...[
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
                                      error:
                                          _mantenedorError
                                              ? 'Selecciona un mantenedor.'
                                              : null,
                                      seleccion:
                                          _mantenedor == null
                                              ? {}
                                              : {_mantenedor!},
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
                          ),
                          const SizedBox(height: 18),
                          if (_saveError != null) ...[
                            Text(
                              _saveError!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                            const SizedBox(height: 18),
                          ],
                          Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton.icon(
                              onPressed: _saving ? null : _save,
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF188654),
                                foregroundColor: Colors.white,
                                minimumSize: const Size(150, 60),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              icon: const Icon(Icons.save_outlined),
                              label: Text(_saving ? 'Guardando...' : 'Agregar'),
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
}

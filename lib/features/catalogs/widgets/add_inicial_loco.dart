import 'package:flutter/material.dart';

import '../../login/models/auth_exception.dart';
import '../services/iniciales_loco_service.dart';

Future<bool?> showAddInicialLocoDialog({
  required BuildContext context,
  InicialesLocoService? service,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AddInicialLocoDialog(service: service),
  );
}

class AddInicialLocoDialog extends StatefulWidget {
  const AddInicialLocoDialog({super.key, this.service});

  final InicialesLocoService? service;

  @override
  State<AddInicialLocoDialog> createState() => _AddInicialLocoDialogState();
}

class _AddInicialLocoDialogState extends State<AddInicialLocoDialog> {
  static const _slate = Color(0xFF455560);
  static const _green = Color(0xFF188654);

  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  late final _service = widget.service ?? InicialesLocoService();
  bool _saving = false;
  String? _saveError;

  @override
  void dispose() {
    _descriptionController.dispose();
    if (widget.service == null) _service.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await _service.createInicialLoco(
        descInicialLoco: _descriptionController.text.trim(),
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
          context: ErrorDescription('al guardar la locomotora externa'),
        ),
      );
      if (!mounted) return;
      setState(
        () => _saveError = 'Ocurrió un error al guardar la locomotora externa.',
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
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
              color: _slate,
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'AGREGAR LOCOMOTORA EXTERNA',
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
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          validator: (value) {
                            final description = value?.trim() ?? '';
                            if (description.isEmpty) {
                              return 'Necesitas llenar este campo.';
                            }
                            if (description.characters.length > 4) {
                              return 'No se admiten más de 4 caracteres.';
                            }
                            return null;
                          },
                          decoration: const InputDecoration(
                            labelText: 'Descripción de locomotora externa',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        if (_saveError != null) ...[
                          const SizedBox(height: 18),
                          Text(
                            _saveError!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.icon(
                            onPressed: _saving ? null : _save,
                            style: FilledButton.styleFrom(
                              backgroundColor: _green,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(150, 48),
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

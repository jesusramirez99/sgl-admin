import 'package:flutter/material.dart';

import '../../login/models/auth_exception.dart';
import '../models/mantenedor.dart';
import '../services/mantenedores_service.dart';

Future<bool?> showEditMantenedoresDialog({
  required BuildContext context,
  required Mantenedor mantenedor,
  MantenedoresService? service,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder:
        (context) =>
            EditMantenedoresDialog(mantenedor: mantenedor, service: service),
  );
}

class EditMantenedoresDialog extends StatefulWidget {
  const EditMantenedoresDialog({
    super.key,
    required this.mantenedor,
    this.service,
  });

  final Mantenedor mantenedor;
  final MantenedoresService? service;

  @override
  State<EditMantenedoresDialog> createState() => _EditMantenedoresDialogState();
}

class _EditMantenedoresDialogState extends State<EditMantenedoresDialog> {
  static const _slate = Color(0xFF455560);
  static const _amber = Color(0xFFF29D12);

  final _formKey = GlobalKey<FormState>();
  late final _descriptionController = TextEditingController(
    text: widget.mantenedor.descMantenedor,
  );
  late final _service = widget.service ?? MantenedoresService();
  bool _saving = false;
  String? _saveError;

  @override
  void dispose() {
    _descriptionController.dispose();
    if (widget.service == null) _service.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await _service.updateMantenedor(
        widget.mantenedor.copyWith(
          descMantenedor: _descriptionController.text.trim(),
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
          context: ErrorDescription('al editar el mantenedor'),
        ),
      );
      if (!mounted) return;
      setState(() => _saveError = 'Ocurrió un error al editar el mantenedor.');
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
                      'EDITAR MANTENEDOR',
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
                            labelText: 'Descripción del mantenedor',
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
                              backgroundColor: _amber,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(150, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            icon: const Icon(Icons.save_outlined),
                            label: Text(
                              _saving ? 'Guardando...' : 'Guardar cambios',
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

import 'package:flutter/material.dart';

class SelectorOpciones<T> extends StatefulWidget {
  const SelectorOpciones({
    super.key,
    required this.label,
    required this.opciones,
    required this.seleccion,
    required this.onChanged,
    this.bloqueadas = const {},
    this.multiple = false,
    this.error,
  });

  final String label;
  final Map<T, String> opciones;
  final Set<T> seleccion;
  final ValueChanged<Set<T>> onChanged;
  final Set<T> bloqueadas;
  final bool multiple;
  final String? error;

  @override
  State<SelectorOpciones<T>> createState() => _SelectorOpcionesState<T>();
}

class _SelectorOpcionesState<T> extends State<SelectorOpciones<T>> {
  final _anchorKey = GlobalKey();
  double _menuHeight = 240;

  Future<void> _toggleMenu(MenuController controller) async {
    if (controller.isOpen) {
      controller.close();
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    final anchorContext = _anchorKey.currentContext!;
    await Scrollable.ensureVisible(
      anchorContext,
      alignment: 0.1,
      duration: const Duration(milliseconds: 150),
    );
    if (!mounted) return;
    final anchor = _anchorKey.currentContext!.findRenderObject()! as RenderBox;
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final bottom =
        anchor
            .localToGlobal(Offset(0, anchor.size.height), ancestor: overlay)
            .dy;
    setState(
      () => _menuHeight = (overlay.size.height - bottom - 8).clamp(0, 200),
    );
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) controller.open();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final selectedLabels = [
        for (final entry in widget.opciones.entries)
          if (widget.seleccion.contains(entry.key)) entry.value,
      ];
      return MenuAnchor(
        crossAxisUnconstrained: false,
        style: MenuStyle(
          alignment: AlignmentDirectional.bottomStart,
          visualDensity: VisualDensity.standard,
          minimumSize: WidgetStatePropertyAll(Size(constraints.maxWidth, 0)),
          maximumSize: WidgetStatePropertyAll(
            Size(constraints.maxWidth, _menuHeight),
          ),
        ),
        menuChildren: [
          for (final opcion in widget.opciones.entries)
            Semantics(
              checked:
                  widget.multiple
                      ? widget.seleccion.contains(opcion.key)
                      : null,
              child: MenuItemButton(
                closeOnActivate: !widget.multiple,
                leadingIcon:
                    widget.multiple
                        ? Icon(
                          widget.seleccion.contains(opcion.key)
                              ? Icons.check_box
                              : Icons.check_box_outline_blank,
                        )
                        : null,
                onPressed:
                    widget.bloqueadas.contains(opcion.key)
                        ? null
                        : () {
                          final seleccion = {...widget.seleccion};
                          if (widget.multiple) {
                            if (!seleccion.add(opcion.key)) {
                              seleccion.remove(opcion.key);
                            }
                          } else {
                            seleccion
                              ..clear()
                              ..add(opcion.key);
                          }
                          widget.onChanged(seleccion);
                        },
                child: Text(opcion.value, overflow: TextOverflow.ellipsis),
              ),
            ),
        ],
        builder:
            (context, controller, child) => InkWell(
              key: _anchorKey,
              onTap: () => _toggleMenu(controller),
              child: InputDecorator(
                isEmpty: selectedLabels.isEmpty,
                decoration: InputDecoration(
                  labelText: widget.label,
                  border: const OutlineInputBorder(),
                  errorText: widget.error,
                  suffixIcon: const Icon(Icons.arrow_drop_down),
                ),
                child: Text(
                  selectedLabels.join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
      );
    },
  );
}

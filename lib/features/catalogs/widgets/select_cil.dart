import 'package:flutter/material.dart';

class SelectCil extends StatelessWidget {
  const SelectCil({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.width,
    this.height,
    this.menuHeight = 240,
  });

  /// CIL disponibles: clave del CIL → descripción (puede estar vacía).
  final Map<String, String> options;
  final String? value;
  final ValueChanged<String> onChanged;
  final bool enabled;

  /// Ancho del dropdown y de su menú; si es `null` ocupa el ancho del contenedor.
  final double? width;

  /// Alto total del dropdown (mínimo efectivo 48); si es `null` mide 76.
  final double? height;

  /// Alto máximo de la lista; con más opciones hace scroll. Si la lista no
  /// cabe debajo del campo, Flutter la abre hacia arriba.
  final double menuHeight;

  static const _underline = UnderlineInputBorder(
    borderSide: BorderSide(color: Color(0xFF777777)),
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      // DropdownMenu despliega la lista debajo del campo y con su mismo ancho.
      child: DropdownMenu<String>(
        key: ValueKey(value),
        width: width,
        expandedInsets: width == null ? EdgeInsets.zero : null,
        menuHeight: menuHeight,
        initialSelection: options.containsKey(value) ? value : null,
        enabled: enabled && options.length > 1,
        requestFocusOnTap: false,
        label: const Text('CIL'),
        trailingIcon: const Icon(Icons.arrow_drop_down),
        selectedTrailingIcon: const Icon(Icons.arrow_drop_up),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF3F3F3),
          // Mismo padding vertical que el filtro (18) para que ambos midan 76.
          contentPadding: EdgeInsets.symmetric(
            horizontal: 10,
            vertical: height == null ? 18 : ((height! - 40) / 2).clamp(0, 200),
          ),
          enabledBorder: _underline,
          disabledBorder: _underline,
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF455560), width: 2),
          ),
        ),
        dropdownMenuEntries: [
          for (final MapEntry(key: id, value: description) in options.entries)
            DropdownMenuEntry(
              value: id,
              label: description.isEmpty ? id : '$id - $description',
              labelWidget: Text(
                description.isEmpty ? id : '$id - $description',
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onSelected: (selected) {
          if (selected != null && selected != value) onChanged(selected);
        },
      ),
    );
  }
}

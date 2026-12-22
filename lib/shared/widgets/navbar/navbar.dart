import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class Navbar extends StatelessWidget implements PreferredSizeWidget {
  const Navbar({
    super.key,
    required this.onSideNavToggled,
    //required this.onSelectCil,
    required this.onLogout,
    this.logo,
  });

  final ValueChanged<bool> onSideNavToggled;
  //final VoidCallback? onSelectCil;
  final VoidCallback onLogout;
  final Widget? logo;

  static const _background = Color(0xFF455560);
  static const _hover = Color(0xFF6A9CD2);
  static const _logoAsset = 'assets/images/logotipo-GM_white.svg';

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 600;
        return AppBar(
          backgroundColor: _background,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          automaticallyImplyLeading: false,
          titleSpacing: 8,
          leading: IconButton(
            tooltip: 'Abrir menu',
            hoverColor: const Color(0xFF9DC1D8),
            onPressed: () => onSideNavToggled(true),
            icon: const Icon(Icons.menu),
          ),
          title: SizedBox(
            width: 170,
            height: 50,
            child:
                logo ??
                SvgPicture.asset(
                  _logoAsset,
                  fit: BoxFit.contain,
                  semanticsLabel: 'Grupo Mexico Transportes',
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                  placeholderBuilder: (context) => const SizedBox.expand(),
                  errorBuilder:
                      (context, error, stackTrace) => const Center(
                        child: Text(
                          'Grupo Mexico',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                ),
          ),
          actions: [
            if (compact) ...[
              /*IconButton(
                tooltip: 'Cambiar de CIL',
                hoverColor: _hover,
                onPressed: onSelectCil,
                icon: const Icon(Icons.manage_history),
              ),*/
              IconButton(
                tooltip: 'Cerrar sesi\u00f3n',
                hoverColor: _hover,
                onPressed: onLogout,
                icon: const Icon(Icons.logout),
              ),
            ] else ...[
              /*TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  overlayColor: _hover,
                ),
                onPressed: onSelectCil,
                icon: const Icon(Icons.manage_history),
                label: const Text('Cambiar de CIL'),
              ),*/
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  overlayColor: _hover,
                ),
                onPressed: onLogout,
                icon: const Icon(Icons.logout),
                label: const Text('Cerrar sesi\u00f3n'),
              ),
            ],
            const SizedBox(width: 8),
          ],
        );
      },
    );
  }
}

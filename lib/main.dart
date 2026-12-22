import 'package:flutter/material.dart';
import 'package:sil/features/catalogs/pages/catalogo_entregas/catalogo_entregas.dart';
import 'package:sil/features/catalogs/pages/catalogo_inspecciones/catalogo_inspecciones.dart';

import 'features/catalogs/pages/catalogo_acciones/catalogo_acciones.dart';
import 'features/catalogs/pages/catalogo_auditoria/catalogo_auditoria.dart';
import 'features/catalogs/pages/catalogo_banios/catalogo_banios.dart';
import 'features/catalogs/pages/catalogo_cil/catalogo_cil.dart';
import 'features/catalogs/pages/catalogo_empleados/catalogo_empleados.dart';
import 'features/catalogs/pages/catalogo_iniciales_locos/catalogo_iniciales_locos.dart';
import 'features/catalogs/pages/catalogo_locomotoras/catalogo_locomotoras.dart';
import 'features/catalogs/pages/catalogo_mantenedores/catalogo_mantenedores.dart';
import 'features/login/pages/login_page.dart';
import 'features/login/services/login_service.dart';
import 'features/login/widgets/session_guard.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _loginService = LoginService();

  @override
  void dispose() {
    _loginService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SIL',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: LoginPage(
        onLogin: (noEmpleado, password) async {
          await _loginService.login(noEmpleado, password);
        },
        successRoute: '/catalogo-empleados',
      ),
      routes: {
        '/catalogo-cil':
            (context) => SessionGuard(
              loginService: _loginService,
              builder:
                  (context, onLogout) => CatalogoCilPage(
                    onLogout: onLogout,
                    onNavigate:
                        (route) => _navigateFromSidebar(
                          context,
                          route,
                          '/dashboard/dashboard/cil',
                        ),
                  ),
            ),
        '/catalogo-inspecciones':
            (context) => SessionGuard(
              loginService: _loginService,
              builder:
                  (context, onLogout) => CatalogoInspeccionesPage(
                    onLogout: onLogout,
                    onNavigate:
                        (route) => _navigateFromSidebar(
                          context,
                          route,
                          '/dashboard/dashboard/inspecciones',
                        ),
                  ),
            ),
        '/catalogo-entregas':
            (context) => SessionGuard(
              loginService: _loginService,
              builder:
                  (context, onLogout) => CatalogoEntregasPage(
                    onLogout: onLogout,
                    onNavigate:
                        (route) => _navigateFromSidebar(
                          context,
                          route,
                          '/dashboard/dashboard/entregas',
                        ),
                  ),
            ),
        '/catalogo-empleados':
            (context) => SessionGuard(
              loginService: _loginService,
              builder:
                  (context, onLogout) => CatalogoEmpleadosPage(
                    onLogout: onLogout,
                    onNavigate:
                        (route) => _navigateFromSidebar(
                          context,
                          route,
                          CatalogoEmpleadosPage.sidebarRoute,
                        ),
                  ),
            ),
        '/catalogo-banios':
            (context) => SessionGuard(
              loginService: _loginService,
              builder:
                  (context, onLogout) => CatalogoBaniosPage(
                    onLogout: onLogout,
                    onNavigate:
                        (route) => _navigateFromSidebar(
                          context,
                          route,
                          CatalogoBaniosPage.sidebarRoute,
                        ),
                  ),
            ),
        '/catalogo-acciones':
            (context) => SessionGuard(
              loginService: _loginService,
              builder:
                  (context, onLogout) => CatalogoAccionesPage(
                    onLogout: onLogout,
                    onNavigate:
                        (route) => _navigateFromSidebar(
                          context,
                          route,
                          CatalogoAccionesPage.sidebarRoute,
                        ),
                  ),
            ),
        '/catalogo-locomotoras':
            (context) => SessionGuard(
              loginService: _loginService,
              builder:
                  (context, onLogout) => CatalogoLocomotorasPage(
                    onLogout: onLogout,
                    onNavigate:
                        (route) => _navigateFromSidebar(
                          context,
                          route,
                          CatalogoLocomotorasPage.sidebarRoute,
                        ),
                  ),
            ),
        '/catalogo-iniciales-locos':
            (context) => SessionGuard(
              loginService: _loginService,
              builder:
                  (context, onLogout) => CatalogoInicialesLocosPage(
                    onLogout: onLogout,
                    onNavigate:
                        (route) => _navigateFromSidebar(
                          context,
                          route,
                          CatalogoInicialesLocosPage.sidebarRoute,
                        ),
                  ),
            ),
        '/catalogo-mantenedores':
            (context) => SessionGuard(
              loginService: _loginService,
              builder:
                  (context, onLogout) => CatalogoMantenedoresPage(
                    onLogout: onLogout,
                    onNavigate:
                        (route) => _navigateFromSidebar(
                          context,
                          route,
                          CatalogoMantenedoresPage.sidebarRoute,
                        ),
                  ),
            ),
        '/catalogo-auditoria':
            (context) => SessionGuard(
              loginService: _loginService,
              builder:
                  (context, onLogout) => CatalogoAuditoriaPage(
                    onLogout: onLogout,
                    onNavigate:
                        (route) => _navigateFromSidebar(
                          context,
                          route,
                          CatalogoAuditoriaPage.sidebarRoute,
                        ),
                  ),
            ),
      },
    );
  }

  void _navigateFromSidebar(
    BuildContext context,
    String route,
    String currentRoute,
  ) {
    if (route == currentRoute) return;

    final destination = switch (route) {
      '/dashboard/dashboard/cil' => '/catalogo-cil',
      '/dashboard/dashboard/inspecciones' => '/catalogo-inspecciones',
      '/dashboard/dashboard/entregas' => '/catalogo-entregas',
      CatalogoAccionesPage.sidebarRoute => '/catalogo-acciones',
      CatalogoBaniosPage.sidebarRoute => '/catalogo-banios',
      CatalogoEmpleadosPage.sidebarRoute => '/catalogo-empleados',
      CatalogoLocomotorasPage.sidebarRoute => '/catalogo-locomotoras',
      CatalogoInicialesLocosPage.sidebarRoute => '/catalogo-iniciales-locos',
      CatalogoMantenedoresPage.sidebarRoute => '/catalogo-mantenedores',
      CatalogoAuditoriaPage.sidebarRoute => '/catalogo-auditoria',
      _ => null,
    };

    if (destination == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Esta seccion todavia no esta disponible.'),
        ),
      );
      return;
    }

    Navigator.pushNamed(context, destination);
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}

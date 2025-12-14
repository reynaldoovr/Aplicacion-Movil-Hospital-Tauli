import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'src/ui/screens/home_screen.dart';
import 'src/ui/screens/crear_intervencio_screen.dart';
import 'src/ui/screens/lista_intervencions.dart';
import 'src/ui/screens/detall_intervencions_screen.dart';
import 'src/ui/screens/lista_protocols_screen.dart';
import 'src/ui/screens/detall_protocol_screen.dart';
import 'src/ui/screens/login_registre.dart';
import 'src/ui/screens/detall_complet_screen.dart';
import 'src/ui/screens/consultar_intervencio_screen.dart';

void main() {
  runApp(const ProviderScope(child: MonitoritzacioUrgenciesApp()));
}

class MonitoritzacioUrgenciesApp extends StatelessWidget {
  const MonitoritzacioUrgenciesApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Monitorització Urgències',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/crear': (context) => const CrearIntervencioScreen(),
        '/lista': (context) => const ListaIntervencionsScreen(),
        '/detall': (context) => const DetallIntervencioScreen(),
        '/protocols': (context) => const ListaProtocolsScreen(),
        '/detallProtocol': (context) => const DetallProtocolScreen(),
        '/login': (context) => const LoginRegistreScreen(),
        '/detallComplet': (context) => const DetallCompletScreen(),
        '/consultarIntervencio': (context) => const ConsultarIntervencioScreen(),
      },
    );
  }
}

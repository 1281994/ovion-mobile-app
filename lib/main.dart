import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'routes/app_routes.dart';
import 'providers/candidate_provider.dart';
import 'providers/company_provider.dart';
import 'providers/w4_form_provider.dart';
import 'providers/usuario_provider.dart';
import 'providers/notification_provider.dart'; // <-- Agregado
import 'providers/system_notification_provider.dart';



void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CandidateProvider()),
        ChangeNotifierProvider(create: (_) => CompanyProvider()),
        ChangeNotifierProvider(create: (_) => W4FormProvider()),
        ChangeNotifierProvider(create: (_) => UsuarioProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()), // <-- Agregado
        ChangeNotifierProvider(create: (_) => SystemNotificationProvider()), // <-- Para Cliente
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ovion App',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/splash', // Splash es la pantalla inicial
      onGenerateRoute: AppRoutes.generateRoute, // Usa tu sistema de rutas
    );
  }
}

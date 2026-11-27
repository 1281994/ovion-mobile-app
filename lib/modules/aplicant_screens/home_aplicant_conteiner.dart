import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../providers/usuario_provider.dart';
import '../../../providers/notification_provider.dart';
import '../../../widgets/custom_alert_dialog.dart';
import '../../../widgets/custom_panel_bar.dart';
import '../../../widgets/custom_navigation_drawer.dart';

import 'home_aplicant_screens.dart';
import 'job_alert/job_alerts_home.dart';
import 'vacancies/vacancies_screens.dart' as vacancies;
import 'documents/documents_home.dart';
import 'job_applications/job_application_home.dart'; // Importa la pantalla de Job Applications
import 'perfil/perfil_home.dart';
import 'work_experience/work_experience_home.dart';

class HomeVacanciesScreen extends StatefulWidget {
  const HomeVacanciesScreen({super.key});
  @override
  State<HomeVacanciesScreen> createState() => _HomeVacanciesScreenState();
}

class _HomeVacanciesScreenState extends State<HomeVacanciesScreen> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProv = Provider.of<UsuarioProvider>(context, listen: false);
      if (userProv.isAuthenticated) {
        Provider.of<NotificationProvider>(
          context,
          listen: false,
        ).fetchNotifications(userProv.usuario!.token, userProv.usuario!.id);
      }
    });
  } // Por defecto, el panel muestra HomeVacanciesContent

  Widget _currentScreen = const HomeVacanciesContent();
  String _panelTitle = 'Home';

  void _changeScreen(String title) {
    setState(() {
      switch (title) {
        case 'Home':
          _currentScreen = const HomeVacanciesContent();
          _panelTitle = 'Home';
          break;
        case 'Vacancies':
          _currentScreen = const vacancies.VacanciesContent();
          _panelTitle = 'Vacancies';
          break;
        case 'Documents':
          _currentScreen = const DocumentsScreen();
          _panelTitle = 'Documents';
          break;
        case 'Profile':
          final usuarioProvider = Provider.of<UsuarioProvider>(
            context,
            listen: false,
          );
          final userId = usuarioProvider.usuario?.id ?? '';
          _currentScreen = PerfilHomeScreen(
            userId: userId,
          ); // <-- Aquí se carga en el contenedor
          _panelTitle = 'Profile';
          break;
        case 'Work Experience':
          final usuarioProvider = Provider.of<UsuarioProvider>(
            context,
            listen: false,
          );
          final userId = usuarioProvider.usuario?.id ?? '';
          _currentScreen = WorkExperienceHome(
            userId: userId,
          ); // <-- Aquí se carga en el contenedor
          _panelTitle = 'Work Experience';
          break;
        case 'Job Applications':
          final usuarioProvider = Provider.of<UsuarioProvider>(
            context,
            listen: false,
          );
          final userId = usuarioProvider.usuario?.id ?? '';
          _currentScreen = JobApplicationHome(
            userId: userId,
          ); // <-- Aquí se carga en el contenedor
          _panelTitle = 'Job Applications';
          break;
        case 'Job Alerts':
          _currentScreen = const JobAlertsHome();
          _panelTitle = 'Job Alerts';
          break;
        default:
          _currentScreen = const Center(
            child: Text(
              'Screen not available',
              style: TextStyle(color: Colors.white),
            ),
          );
          _panelTitle = title;
      }
    });
  }

  Future<bool> _onWillPop() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => CustomAlertDialog(
        title: '¿Want to exit the app?',
        message: '¿Are you sure you want to close the application?',
        iconColor: Colors.orange,
        buttonColor: const Color.fromARGB(255, 218, 108, 33),
        okText: 'Yes',
        cancelText: 'No',
        showCancel: true,
        onOk: () {
          Navigator.of(context).pop(true);
        },
        onCancel: () {
          Navigator.of(context).pop(false);
        },
      ),
    );
    if (shouldExit == true) {
      SystemNavigator.pop();
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _onWillPop();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
        drawer: CustomNavigationDrawer(onMenuTap: _changeScreen),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              height: 115,
              decoration: const BoxDecoration(
                color: Color.fromARGB(
                  255,
                  11,
                  11,
                  11,
                ), // Color de fondo del panel superior
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                ),
                border: Border(
                  bottom: BorderSide(
                    color: Color.fromARGB(255, 218, 108, 33),
                    width: 3,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Consumer<NotificationProvider>(
                      builder: (context, notifProv, _) {
                        return CustomPanelBar(
                          title: _panelTitle,
                          backgroundColor: const Color.fromARGB(
                            255,
                            53,
                            46,
                            53,
                          ),
                          logoAsset: 'assets/images/splash_logo_ovion.png',
                          hasUnread: notifProv.hasUnread, // New param
                          onMenuPressed: () {
                            scaffoldKey.currentState?.openDrawer();
                          },
                          // Notification bell removed by passing null (omitting the argument)
                          avatar: const CircleAvatar(
                            radius: 18,
                            backgroundColor: Colors.white,
                            child: Icon(
                              Icons.person,
                              color: Color.fromARGB(255, 53, 46, 53),
                            ),
                          ),
                          onAvatarPressed: () {
                            _changeScreen('Profile');
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                color: const Color.fromARGB(255, 0, 0, 0),
                child: _currentScreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

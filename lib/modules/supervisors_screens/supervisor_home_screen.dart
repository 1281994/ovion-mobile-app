import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../../widgets/custom_panel_bar.dart';
import '../../widgets/custom_alert_dialog.dart';
import '../../providers/usuario_provider.dart';
import '../../providers/system_notification_provider.dart';
// Widgets
import 'widgets/supervisor_navigation_drawer.dart';
import 'widgets/supervisor_notifications_modal.dart';
// Screens
import 'screens/projects/supervisor_projects_screen.dart';
import 'screens/vacancies/supervisor_vacancies_screen.dart';
import 'screens/labor_hours/supervisor_labor_hours_screen.dart';

import 'screens/profile/supervisor_profile_screen.dart';

class SupervisorHomeScreen extends StatefulWidget {
  const SupervisorHomeScreen({super.key});

  @override
  State<SupervisorHomeScreen> createState() => _SupervisorHomeScreenState();
}

class _SupervisorHomeScreenState extends State<SupervisorHomeScreen> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  // Default screen
  Widget _currentScreen = const SupervisorProjectsScreen();
  String _panelTitle = 'Projects';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProv = Provider.of<UsuarioProvider>(context, listen: false);
      if (userProv.isAuthenticated) {
        // Fetch notifications using the SystemNotificationProvider
        Provider.of<SystemNotificationProvider>(
          context,
          listen: false,
        ).fetchNotifications(userProv.usuario!.token);
      }
    });
  }

  void _changeScreen(String title) {
    setState(() {
      _panelTitle = title;
      switch (title) {
        case 'Projects':
          _currentScreen = const SupervisorProjectsScreen();
          break;
        case 'Vacancies':
          _currentScreen = const SupervisorVacanciesScreen();
          break;
        case 'Labor Hours Report':
          _currentScreen = const SupervisorLaborHoursScreen();
          break;
        case 'Profile':
          _currentScreen =
              const SupervisorProfileScreen(); // Navigate to new screen
          break;
        default:
          _currentScreen = const Center(
            child: Text(
              'Screen not found',
              style: TextStyle(color: Colors.white),
            ),
          );
      }
    });
  }

  Future<bool> _onWillPop() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => CustomAlertDialog(
        title: 'Want to exit the app?',
        message: 'Are you sure you want to close the application?',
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
        drawer: SupervisorNavigationDrawer(onMenuTap: _changeScreen),
        body: Column(
          children: [
            // Custom Panel Bar
            Container(
              width: double.infinity,
              height: 115,
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 11, 11, 11),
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
                    child: Consumer<SystemNotificationProvider>(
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
                          hasUnread: notifProv.hasUnread,
                          onMenuPressed: () {
                            scaffoldKey.currentState?.openDrawer();
                          },
                          onNotificationPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) =>
                                  SupervisorNotificationsModal(
                                    onClose: () => Navigator.of(context).pop(),
                                  ),
                            );
                          },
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

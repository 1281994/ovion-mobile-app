import 'package:flutter/material.dart';
import '../modules/candidate_screens/candidato_page1.dart';
import '../modules/candidate_screens/candidato_page2.dart';
import '../modules/candidate_screens/candidato_page3.dart';
import '../modules/candidate_screens/candidato_page4.dart';
import '../modules/company_screens/company_page.dart';
import '../modules/company_screens/company_page2.dart';
import '../modules/company_screens/company_page3.dart';
import '../modules/company_screens/terms_conditions_company.dart'; // Importa la pantalla
import '../modules/login_screen.dart';
import '../modules/sign_up_now_screen.dart';
import '../modules/splash_ioon_screen.dart';
import '../modules/aplicant_screens/vacancies/vacancies_screens.dart';
import '../modules/aplicant_screens/vacancies/detalle_vacancies_screen.dart';
import '../modules/aplicant_screens/home_aplicant_conteiner.dart';
import '../modules/candidate_screens/terms_conditions_candidato.dart'; // Importa la pantalla
import '../modules/aplicant_screens/documents/documents_home.dart'; // Importa la pantalla
import '../modules/client_screens/client_home_screen.dart'; // Import Client Home
import '../modules/supervisors_screens/supervisor_home_screen.dart'; // Import Supervisor Home
import '../modules/client_screens/screens/projects/client_projects_details_screen.dart'; // Import Project Details
import '../models/client_project_model.dart';

class AppRoutes {
  static const String detalleVacancy = '/detalle-vacancy';
  static const String vacancies = '/vacancies';
  static const String vacanciesScreens = '/vacancies_screens';
  static const String homeVacancies = '/home-vacancies';
  static const String splash = '/splash';
  static const String login = '/login';
  static const String signUp = '/sign-up';
  static const String candidato = '/candidato-page1';
  static const String candidatoPage2 = '/candidato-page2';
  static const String candidatoPage3 = '/candidato-page3';
  static const String candidatoPage4 = '/candidato-page4';
  static const String companyPage1 = '/company-page1';
  static const String companyPage2 = '/company-page2'; // <-- Agrega esta línea
  static const String companyPage3 = '/company-page3';
  static const String termsConditionsCompany = '/terms_conditions_company'; // Agrega la ruta
  static const String termsConditionsCandidato = '/terms_conditions_candidato'; // Agrega la ruta
  static const String documentsScreen = '/documents-screen'; // Agrega la ruta
  static const String clientHome = '/client-home'; // Client Home Route
  static const String supervisorHome = '/supervisor-home'; // Supervisor Home Route
  
  static const String clientProjectDetails = '/client-project-details'; // New route

  static Route<dynamic> generateRoute(RouteSettings settings) {
    Widget page;
    switch (settings.name) {
      case detalleVacancy:
        final args = settings.arguments as Map<String, dynamic>?;
        page = DetalleVacanciesScreen(
          vacancyId: args?['vacancyId'] ?? '',
        );
        break;
      case homeVacancies:
        page = const HomeVacanciesScreen();
        break;
      case splash:
        page = const SplashIoonScreen();
        break;
      case login:
        page = const LoginScreen();
        break;
      case signUp:
        page = const SignUpScreen();
        break;
      case candidato:
        page = const CandidatoPage1();
        break;
      case candidatoPage2:
        page = const CandidatoPage2();
        break;
      case candidatoPage3:
        page = const CandidatoPage3();
        break;
      case candidatoPage4:
        page = const CandidatoPage4();
        break;
      case companyPage1:
        page = const CompanyPage1();
        break;
      case companyPage2:
        page = const CompanyPage2();
        break;
      case companyPage3:
        page = const CompanyPage3();
        break;
      case termsConditionsCompany:
        page = const TermsConditionsPage();
        break;
      case termsConditionsCandidato:
        page = const TermsConditionsCandidatoPage();
        break;
      case vacancies:
        page = const VacanciesScreen();
        break;
      case vacanciesScreens:
        page = const VacanciesScreen();
        break;
      case documentsScreen:
        page = const DocumentsScreen();
        break;
      case clientHome:
        page = const ClientHomeScreen();
        break;
      case supervisorHome:
        page = const SupervisorHomeScreen();
        break;
      // New case
      case clientProjectDetails:
         final args = settings.arguments as ClientProject;
         page = ClientProjectDetailsScreen(project: args);
         break;
      default:
        page = const Scaffold(body: Center(child: Text('Page not found')));
    }
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, 1.0);
        const end = Offset.zero;
        const curve = Curves.ease;
        final tween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: curve));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
      transitionDuration: const Duration(milliseconds: 400),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'design_system.dart';
import 'theme_provider.dart';
import 'tasks_provider.dart';
import 'auth/onboarding_screen.dart';
import 'auth/login_screen.dart';
import 'auth/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/service_details_screen.dart';
import 'screens/taskers_list_screen.dart';
import 'screens/category_professions_screen.dart';
import 'screens/tasker_profile_screen.dart';
import 'screens/booking_screen.dart';
import 'screens/my_tasks_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/chat_details_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/client_edit_profile_screen.dart';

import 'screens/settings_screen.dart';
import 'auth/worker_complete_data_screen.dart';
import 'auth/prov_complete_profile_screen.dart';
import 'screens_prov/prov_home_screen.dart';
import 'screens_prov/profile_screen.dart';
import 'screens_prov/upload_work_screen.dart';
import 'screens_prov/pending_approval_screen.dart';
import 'supabase_config.dart';
import 'utils/app_logger.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppLogger.info('App starting: initializing bindings and Supabase');
  SupabaseConfig.ensureConfigured();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );
  AppLogger.info('Supabase initialized');
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: AppGradients.adminEnd,
      systemNavigationBarIconBrightness: Brightness.light,
      statusBarColor: Colors.transparent,
    ),
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider(create: (context) => TasksProvider()),
      ],
      child: const MyApp(),
    ),
  );
  AppLogger.info('runApp executed');
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'Tasker - خدمة الحجز',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.getTheme(),
      // RTL Support
      builder: (context, child) {
        return Directionality(textDirection: TextDirection.rtl, child: child!);
      },
      initialRoute: '/onboarding',
      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
        '/service_details': (context) => const ServiceDetailsScreen(),
        '/taskers_list': (context) => const TaskersListScreen(),
        '/category_professions': (context) => const CategoryProfessionsScreen(),
        '/tasker_profile': (context) => const TaskerProfileScreen(),
        '/booking': (context) => const BookingScreen(),
        '/my_tasks': (context) => const MyTasksScreen(),
        '/chat': (context) => const ChatScreen(),
        '/chat_details': (context) => const ChatDetailsScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/client_edit_profile': (context) => const ClientEditProfileScreen(),

        '/settings': (context) => const SettingsScreen(),
        '/worker_complete_data': (context) => const WorkerCompleteDataScreen(),
        '/prov_complete_profile':
            (context) => const ProvCompleteProfileScreen(),
        '/prov_home': (context) => const ProvHomeScreen(),
        '/prov_profile': (context) => const ProviderProfileScreen(),
        '/prov_upload_work': (context) => const UploadWorkScreen(),
        '/notifications': (context) => const NotificationsScreen(),
        '/pending_approval': (context) => const PendingApprovalScreen(),
      },
    );
  }
}

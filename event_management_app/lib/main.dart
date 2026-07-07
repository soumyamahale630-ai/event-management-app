import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'providers/vendor_provider.dart';
import 'providers/budget_provider.dart';
import 'providers/quotation_provider.dart';
import 'services/vendor_service.dart';
import 'services/budget_service.dart';
import 'services/quotation_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const EventManagerApp());
}

ThemeData _appTheme() => ThemeData(
      colorSchemeSeed: Colors.deepPurple,
      useMaterial3: true,
    );

class EventManagerApp extends StatelessWidget {
  const EventManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: _appTheme(),
            home: const Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }
        final user = snapshot.data;
        if (user == null) {
          return MaterialApp(
            title: 'Event Manager',
            debugShowCheckedModeBanner: false,
            theme: _appTheme(),
            home: const LoginScreen(),
          );
        }
        // IMPORTANT: providers are set up here, above this MaterialApp's own
        // Navigator, so every screen pushed via Navigator.push (vendor/budget
        // /quotation forms, previews, etc.) is a descendant of them and can
        // safely call context.read/watch. Creating providers *inside* a
        // pushed route's subtree would make them invisible to sibling
        // routes in the Navigator's overlay.
        return MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => VendorProvider(service: VendorService(uid: user.uid)),
            ),
            ChangeNotifierProvider(
              create: (_) => BudgetProvider(service: BudgetService(uid: user.uid)),
            ),
            ChangeNotifierProvider(
              create: (_) => QuotationProvider(service: QuotationService(uid: user.uid)),
            ),
          ],
          child: MaterialApp(
            title: 'Event Manager',
            debugShowCheckedModeBanner: false,
            theme: _appTheme(),
            home: HomeScreen(uid: user.uid),
          ),
        );
      },
    );
  }
}


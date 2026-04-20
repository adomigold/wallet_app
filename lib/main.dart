import 'package:flutter/material.dart';
import 'services/api_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'utils/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiService().loadToken();
  runApp(const WalletApp());
}

class WalletApp extends StatelessWidget {
  const WalletApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Digital Wallet',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home:
            ApiService().isLoggedIn ? const HomeScreen() : const LoginScreen(),
      );
}

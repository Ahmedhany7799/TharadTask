import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/screens/login_page.dart';
import 'features/auth/presentation/screens/register_page.dart';
import 'features/auth/presentation/screens/otp_page.dart';
import 'features/auth/presentation/screens/profile_page.dart';

class MyAppEntry extends StatelessWidget {
  const MyAppEntry({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Tharad Task',
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Roboto',
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        ),
        initialRoute: '/login',
        routes: {
          '/login': (_) => const Directionality(textDirection: TextDirection.rtl, child: LoginPage()),
          '/register': (_) => const Directionality(textDirection: TextDirection.rtl, child: RegisterPage()),
          '/profile': (_) => const Directionality(textDirection: TextDirection.rtl, child: ProfileScreen()),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/otp') {
            final args = (settings.arguments ?? <String, dynamic>{}) as Map<String, dynamic>;
            final email = args['email'] ?? '';
            return MaterialPageRoute(
              builder: (_) => Directionality(textDirection: TextDirection.rtl, child: OtpPage(email: email)),
            );
          }
          return null;
        },
      ),
    );
  }
}

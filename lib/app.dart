import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'data/cloudinary_image_repository.dart';
import 'data/firebase_auth_repository.dart';
import 'data/firestore_item_repository.dart';
import 'data/firestore_user_repository.dart';
import 'models/lost_found_item.dart';
import 'repositories/auth_repository.dart';
import 'repositories/image_storage_repository.dart';
import 'repositories/item_repository.dart';
import 'repositories/user_repository.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/connectivity_viewmodel.dart';
import 'views/auth/auth_gate.dart';
import 'views/auth/forgot_password_screen.dart';
import 'views/auth/register_screen.dart';
import 'views/items/item_detail_screen.dart';
import 'views/items/item_form_screen.dart';
import 'views/profile/profile_screen.dart';

class CampusTrouvesApp extends StatelessWidget {
  const CampusTrouvesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<UserRepository>(create: (_) => FirestoreUserRepository()),
        Provider<ItemRepository>(create: (_) => FirestoreItemRepository()),
        Provider<ImageStorageRepository>(
          create: (_) => CloudinaryImageRepository(),
        ),
        Provider<AuthRepository>(
          create: (context) => FirebaseAuthRepository(
            users: context.read<UserRepository>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => AuthViewModel(context.read<AuthRepository>()),
        ),
        ChangeNotifierProvider(create: (_) => ConnectivityViewModel()),
      ],
      child: MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        locale: const Locale('fr'),
        supportedLocales: const [Locale('fr')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const AuthGate(),
        onGenerateRoute: _onGenerateRoute,
      ),
    );
  }

  static Route<void> _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RegisterScreen.route:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case ForgotPasswordScreen.route:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      case ProfileScreen.route:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case ItemFormScreen.route:
        final item = settings.arguments as LostFoundItem?;
        return MaterialPageRoute(builder: (_) => ItemFormScreen(item: item));
      case ItemDetailScreen.route:
        final item = settings.arguments! as LostFoundItem;
        return MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item));
      default:
        return MaterialPageRoute(builder: (_) => const AuthGate());
    }
  }
}

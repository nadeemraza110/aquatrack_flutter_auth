import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/network/dio_client.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_api_service.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/screens/splash_screen.dart';

class AquaTrackApp extends StatelessWidget {
  const AquaTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AuthProvider>(
      create: (_) {
        late final AuthProvider authProvider;

        // DioClient needs a callback for "refresh token failed" so it can
        // kick the user back to login from anywhere in the app.
        final dioClient = DioClient.init(() => authProvider.forceLogout());
        final authApi = AuthApiService(dioClient);
        final authRepository = AuthRepository(authApi);
        authProvider = AuthProvider(authRepository);

        return authProvider;
      },
      child: MaterialApp(
        title: 'AquaTrack',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const SplashScreen(),
      ),
    );
  }
}

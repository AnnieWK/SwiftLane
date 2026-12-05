import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/app_state.dart';
import 'core/constants/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SwiftLaneApp());
}

class SwiftLaneApp extends StatelessWidget {
  const SwiftLaneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: MaterialApp(
        title: 'SwiftLane',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
        builder: (context, child) {
          final media = MediaQuery.of(context);
          if (child == null) return const SizedBox.shrink();
          if (media.size.width <= 600) return child;

          const mobileWidth = 430.0;
          return ColoredBox(
            color: AppColors.navyDark,
            child: Center(
              child: Container(
                width: mobileWidth,
                height: media.size.height,
                decoration: const BoxDecoration(
                  color: AppColors.offWhite,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black45,
                      blurRadius: 28,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: MediaQuery(
                  data: media.copyWith(
                    size: Size(mobileWidth, media.size.height),
                  ),
                  child: child,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

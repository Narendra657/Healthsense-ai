import 'package:healthsense_ai/models/models.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'constants/app_constants.dart';
import 'providers/app_providers.dart' as app_providers;
import 'screens/home_screen.dart';
import 'screens/prediction_input_screen.dart';
import 'screens/results_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/image_analysis_screen.dart';
import 'screens/history_screen.dart';
import 'services/api_service.dart';

void main() {
  runApp(const HealthSenseApp());
}

class HealthSenseApp extends StatelessWidget {
  const HealthSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiService = ApiService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => app_providers.ApiProvider(apiService: apiService),
        ),
        ChangeNotifierProvider(
          create: (_) => app_providers.HealthProvider(apiService: apiService),
        ),
        ChangeNotifierProvider(
          create: (_) => app_providers.ChatProvider(apiService: apiService),
        ),
        ChangeNotifierProvider(
          create: (_) => app_providers.ImageProvider(apiService: apiService),
        ),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            brightness: Brightness.light,
          ),
          textTheme: GoogleFonts.poppinsTextTheme(),
          scaffoldBackgroundColor: AppColors.background,
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.textLight,
            elevation: 0,
            centerTitle: true,
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const HomeScreen(),
          '/prediction': (context) => const PredictionInputScreen(),
          '/results': (context) {
            final args = ModalRoute.of(context)?.settings.arguments as HealthData?;
            return ResultsScreen(
              healthData: args ??
                  const HealthData(
                    age: 30,
                    bloodPressureSystolic: 120,
                    bloodPressureDiastolic: 80,
                    cholesterol: 200,
                    glucose: 100,
                    bmi: 25.0,
                    heartRate: 70,
                    smokingStatus: false,
                    diabetesStatus: false,
                    hypertensionStatus: false,
                    exerciseHoursPerWeek: 3.0,
                    alcoholConsumption: 1.0,
                    sleepHours: 7.0,
                  ),
            );
          },
          '/chat': (context) => const ChatScreen(),
          '/image': (context) => const ImageAnalysisScreen(),
          '/history': (context) => const HistoryScreen(),
        },
      ),
    );
  }
}

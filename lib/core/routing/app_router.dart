import 'package:go_router/go_router.dart';
import '../../presentation/onboarding/splash_screen.dart';
import '../../presentation/onboarding/welcome_screen.dart';
import '../../presentation/auth/signup_screen.dart';
import '../../presentation/auth/login_screen.dart';
import '../../presentation/dashboard/dashboard_screen.dart';
import '../../presentation/debt/create_debt_screen.dart';
import '../../presentation/debt/debt_details_screen.dart';

final goRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/welcome',
      builder: (context, state) => const WelcomeScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignupScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/create-debt',
      builder: (context, state) => const CreateDebtScreen(),
    ),
    GoRoute(
      path: '/debt/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return DebtDetailsScreen(debtId: id);
      },
    ),
  ],
);

import 'package:expense_tracker/auth/auth_state_provider.dart';
import 'package:expense_tracker/auth/login_screen.dart';
import 'package:expense_tracker/auth/signup_screen.dart';
import 'package:expense_tracker/screens/add_expense_screen.dart';
import 'package:expense_tracker/screens/card_screen.dart';
import 'package:expense_tracker/screens/home_screen.dart';
import 'package:expense_tracker/screens/income_screen.dart';
import 'package:expense_tracker/screens/mainshell.dart';
import 'package:expense_tracker/screens/statics_screen.dart';
import 'package:expense_tracker/screens/splash_screen.dart';
import 'package:expense_tracker/screens/demo_screen.dart';
import 'package:expense_tracker/screens/profile_screen.dart';
import 'package:expense_tracker/screens/update_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final appRouterProvider = Provider<GoRouter>((ref) {

  ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/demo',

    redirect: (context, state) {
      final user = Supabase.instance.client.auth.currentUser;
      final isLoggedIn = user != null;
      final location = state.matchedLocation;

      final isAuthRoute = location == '/login' || location == '/signup';
      final isDemoOrSplash = location == '/demo' || location == '/splash';

      if (!isLoggedIn) { 
        if (isDemoOrSplash || isAuthRoute) return null;
        return '/login';
      }


      if (isDemoOrSplash || isAuthRoute) {
        return '/';
      }

      return null;
    },

    routes: [
      
      GoRoute(path: '/demo', builder: (context, state) => const DemoScreen()),

      GoRoute(
        path: '/splash',
        builder: (context, state) => const OnboardingScreen(),
      ),

      
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),

     
      GoRoute(
        path: '/edit-expense',
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>;
          return EditExpenseScreen(transaction: data);
        },
      ),

      
      ShellRoute(
        builder: (context, state, child) {
          return MainShell(child: child);
        },
        routes: [
          GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
          GoRoute(
            path: '/graph',
            builder: (context, state) => const StaticScreen(),
          ),
          GoRoute(
  path: '/cards',
  builder: (context, state) => const CardsScreen(),
),

          GoRoute(
            path: '/add-expense',
            builder: (context, state) => const AddExpenseScreen(),
          ),
          GoRoute(
            path: '/add-income',
            builder: (context, state) => const AddIncomeScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
});

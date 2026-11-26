import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/features/auth/presentation/auth_screen.dart';
import 'package:flutter_application_2/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter_application_2/shell/home_shell.dart';

/// Shows the app shell when signed in, otherwise the auth screen.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(currentUserIdProvider);
    if (userId != null) {
      return const HomeShell();
    }
    return const AuthScreen();
  }
}

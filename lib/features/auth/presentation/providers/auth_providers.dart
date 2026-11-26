import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_application_2/core/providers/core_providers.dart';
import 'package:flutter_application_2/features/auth/data/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(supabaseClientProvider));
});

/// Emits on every auth change (login, logout, token refresh).
final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(authRepositoryProvider).onAuthStateChange;
});

/// The single auth pivot: the current user's id (or null when signed out).
/// User-scoped providers watch this so login/logout rebuilds them reactively.
final currentUserIdProvider = Provider<String?>((ref) {
  // Depend on the auth stream so this recomputes on sign in/out.
  ref.watch(authStateProvider);
  return ref.watch(authRepositoryProvider).currentUserId;
});

/// Convenience: the signed-in user's email for the profile/settings screen.
final currentUserEmailProvider = Provider<String?>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(authRepositoryProvider).currentUser?.email;
});

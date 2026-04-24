import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/mock_routes.dart';
import '../models/advisory.dart';
import '../models/item.dart';
import '../models/route_model.dart';

final supabaseService = SupabaseService();
const _defaultSupabaseUrl = 'https://pnurszsulnylddovffma.supabase.co';
const _defaultSupabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBudXJzenN1bG55bGRkb3ZmZm1hIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ4Njg3NDUsImV4cCI6MjA5MDQ0NDc0NX0.TtsS9A_By0X7WhaAP1gpQnkjcDuQy6W6YfZvyTiYRew';
const _roleKey = 'app_role';
const _guestLoggedInKey = 'guest_logged_in';
const _guestNameKey = 'guest_name';
const _guestEmailKey = 'guest_email';

class AppUser {
  const AppUser({
    required this.displayName,
    required this.email,
    required this.role,
    required this.isGuest,
  });

  final String displayName;
  final String email;
  final String role;
  final bool isGuest;
}

class SupabaseService extends ChangeNotifier {
  SupabaseService({this.storageBucket = 'images'});
  final String storageBucket;
  bool isInitializing = true;
  bool isLoading = false;
  bool _isSupabaseReady = false;
  String? initializationError;
  String? errorMessage;
  AppUser? currentUser;
  StreamSubscription<AuthState>? _authStateSubscription;

  bool get isSupabaseReady => _isSupabaseReady;
  bool get hasActiveSession => currentUser != null;

  String get currentUserEmail {
    if (currentUser == null) {
      return 'User';
    }
    return currentUser!.email;
  }

  SupabaseClient get client {
    if (!_isSupabaseReady) {
      throw StateError(
        'Supabase is not initialized. Start app with SUPABASE_URL and SUPABASE_ANON_KEY.',
      );
    }
    return Supabase.instance.client;
  }

  Future<void> initialize({
    required String supabaseUrl,
    required String supabaseAnonKey,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final resolvedUrl = _resolveConfigValue(supabaseUrl, _defaultSupabaseUrl);
    final resolvedAnonKey = _resolveConfigValue(
      supabaseAnonKey,
      _defaultSupabaseAnonKey,
    );

    await Supabase.initialize(
      url: resolvedUrl,
      anonKey: resolvedAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
    _authStateSubscription = Supabase.instance.client.auth.onAuthStateChange
        .listen((event) async {
          await _syncUserFromSession(event.session);
          notifyListeners();
        });
    await _syncUserFromSession(Supabase.instance.client.auth.currentSession);
    if (currentUser == null) {
      await _restoreGuestSession(prefs);
    }
    _isSupabaseReady = true;
    initializationError = null;
    isInitializing = false;
    notifyListeners();
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _runGuarded(() async {
      await client.auth.signInWithPassword(email: email, password: password);
      await _syncUserFromSession(client.auth.currentSession);
    });
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    await _runGuarded(() async {
      await client.auth.signUp(email: email, password: password);
      await _syncUserFromSession(client.auth.currentSession);
    });
  }

  Future<void> signInWithGoogle() async {
    await _runGuarded(() async {
      await client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: kIsWeb ? null : 'io.supabase.flutter://login-callback/',
      );
    });
  }

  Future<void> loginAsGuest() async {
    await _runGuarded(() async {
      currentUser = const AppUser(
        displayName: 'Guest User',
        email: 'guest@ptmp.local',
        role: 'viewer',
        isGuest: true,
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_guestLoggedInKey, true);
      await prefs.setString(_guestNameKey, currentUser!.displayName);
      await prefs.setString(_guestEmailKey, currentUser!.email);
      await prefs.setString(_roleKey, currentUser!.role);
    });
  }

  Future<void> logout() async {
    await _runGuarded(() async {
      await client.auth.signOut();
      await GoogleSignIn().signOut();

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_guestLoggedInKey);
      await prefs.remove(_guestNameKey);
      await prefs.remove(_guestEmailKey);
      await prefs.remove(_roleKey);
      currentUser = null;
    });
  }

  Future<List<RouteModel>> fetchRoutes() async {
    try {
      final data = await client
          .from('routes')
          .select('id, route_name, terminals, fare, via_landmarks, route_views')
          .order('route_name');
      final routes = (data as List<dynamic>)
          .map((row) => RouteModel.fromMap(row as Map<String, dynamic>))
          .toList();
      return routes.isEmpty ? mockRoutes : routes;
    } catch (_) {
      return mockRoutes;
    }
  }

  Future<List<Advisory>> fetchPinnedAdvisories() async {
    final data = await client.from('advisories').select();
    final advisories = (data as List<dynamic>)
        .map((row) => Advisory.fromMap(row as Map<String, dynamic>))
        .where((advisory) => advisory.isActive)
        .toList(growable: false);
    return _sortAdvisories(advisories);
  }

  Stream<List<Advisory>> streamPinnedAdvisories() {
    late final StreamController<List<Advisory>> controller;
    StreamSubscription<List<Map<String, dynamic>>>? realtimeSubscription;
    Timer? fallbackRefreshTimer;
    var isDisposed = false;

    Future<void> emitLatestSnapshot() async {
      try {
        final advisories = await fetchPinnedAdvisories();
        if (!isDisposed) {
          controller.add(advisories);
        }
      } catch (error, stackTrace) {
        debugPrint('Failed to refresh advisories snapshot: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    }

    controller = StreamController<List<Advisory>>(
      onListen: () {
        emitLatestSnapshot();
        realtimeSubscription = client
            .from('advisories')
            .stream(primaryKey: ['id'])
            .listen(
              (rows) {
                if (isDisposed) {
                  return;
                }
                controller.add(
                  _sortAdvisories(
                    rows
                        .map((row) => Advisory.fromMap(row))
                        .where((advisory) => advisory.isActive)
                        .toList(growable: false),
                  ),
                );
              },
              onError: (error, stackTrace) async {
                debugPrint('Advisory realtime subscription error: $error');
                if (!isDisposed) {
                  await emitLatestSnapshot();
                }
              },
            );
        fallbackRefreshTimer = Timer.periodic(
          const Duration(seconds: 20),
          (_) => emitLatestSnapshot(),
        );
      },
      onCancel: () async {
        isDisposed = true;
        fallbackRefreshTimer?.cancel();
        await realtimeSubscription?.cancel();
      },
    );

    return controller.stream;
  }

  Stream<List<Item>> streamItems() {
    return client
        .from('items')
        .stream(primaryKey: ['id'])
        .order('created_at')
        .map(
          (rows) => rows
              .map((row) => Item.fromMap(row))
              .toList()
              .reversed
              .toList(growable: false),
        );
  }

  Future<String> uploadItemImage({
    required String userId,
    required Uint8List bytes,
    required String extension,
  }) async {
    final filePath =
        '$userId/${DateTime.now().millisecondsSinceEpoch}.$extension';
    await client.storage
        .from(storageBucket)
        .uploadBinary(
          filePath,
          bytes,
          fileOptions: const FileOptions(upsert: false),
        );
    return client.storage.from(storageBucket).getPublicUrl(filePath);
  }

  Future<void> createItem({
    required String name,
    required String description,
    required String imageUrl,
  }) async {
    await client.from('items').insert({
      'name': name,
      'description': description,
      'image_url': imageUrl,
    });
  }

  Future<void> updateItem({
    required String id,
    required String name,
    required String description,
    required String imageUrl,
  }) async {
    await client
        .from('items')
        .update({
          'name': name,
          'description': description,
          'image_url': imageUrl,
        })
        .eq('id', id);
  }

  Future<void> deleteItem(String id) async {
    await client.from('items').delete().eq('id', id);
  }

  List<Advisory> _sortAdvisories(List<Advisory> advisories) {
    final sorted = advisories.toList(growable: false);
    sorted.sort((a, b) {
      final left = a.publishedAt ?? a.createdAt ?? DateTime(1970);
      final right = b.publishedAt ?? b.createdAt ?? DateTime(1970);
      return right.compareTo(left);
    });
    return sorted;
  }

  String _resolveConfigValue(String value, String fallback) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      initializationError = 'Using fallback Supabase config from app defaults.';
      return fallback;
    }
    if (trimmed.contains('YOUR_URL') || trimmed.contains('YOUR_ANON_KEY')) {
      initializationError =
          'Detected placeholder Supabase values. Using fallback project config.';
      return fallback;
    }
    return trimmed;
  }

  Future<void> _runGuarded(Future<void> Function() action) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await action();
    } on AuthException catch (error) {
      errorMessage = error.message;
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _syncUserFromSession(Session? session) async {
    if (session?.user == null) {
      currentUser = null;
      return;
    }
    final user = session!.user;
    final email = user.email ?? 'unknown@ptmp.local';
    final prefs = await SharedPreferences.getInstance();
    final role =
        user.userMetadata?['role']?.toString() ??
        prefs.getString(_roleKey) ??
        'viewer';
    await prefs.setString(_roleKey, role);

    currentUser = AppUser(
      displayName:
          user.userMetadata?['full_name']?.toString() ?? email.split('@').first,
      email: email,
      role: role,
      isGuest: false,
    );
  }

  Future<void> _restoreGuestSession(SharedPreferences prefs) async {
    final hasGuest = prefs.getBool(_guestLoggedInKey) ?? false;
    if (!hasGuest) {
      return;
    }
    currentUser = AppUser(
      displayName: prefs.getString(_guestNameKey) ?? 'Guest User',
      email: prefs.getString(_guestEmailKey) ?? 'guest@ptmp.local',
      role: prefs.getString(_roleKey) ?? 'viewer',
      isGuest: true,
    );
  }

  @override
  void dispose() {
    _authStateSubscription?.cancel();
    super.dispose();
  }
}

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Google Sign-In service.
/// Works on Android, iOS natively via google_sign_in package.
/// On Linux/Desktop, falls back to web OAuth2 via flutter_web_auth_2.
class GoogleAuthService {
  static final GoogleAuthService _instance = GoogleAuthService._internal();
  factory GoogleAuthService() => _instance;
  GoogleAuthService._internal();

  // TODO: Replace with your actual Web Client ID from Google Cloud Console
  // Go to: https://console.cloud.google.com/ → APIs & Services → Credentials
  static const String _webClientId =
      'YOUR_WEB_CLIENT_ID.apps.googleusercontent.com';

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS
        ? null // Uses google-services.json on Android, GoogleService-Info.plist on iOS
        : _webClientId,
    scopes: [
      'email',
      'profile',
      'openid',
    ],
  );

  /// Signs in with Google and returns user info.
  /// Returns null if the user cancels.
  Future<GoogleSignInResult?> signIn() async {
    try {
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      if (account == null) return null; // User cancelled

      final GoogleSignInAuthentication auth = await account.authentication;

      return GoogleSignInResult(
        email: account.email,
        displayName: account.displayName ?? '',
        photoUrl: account.photoUrl,
        idToken: auth.idToken,
        accessToken: auth.accessToken,
      );
    } catch (e) {
      debugPrint('Google Sign-In error: $e');
      rethrow;
    }
  }

  /// Signs out the current Google user.
  Future<void> signOut() async {
    await _googleSignIn.signOut();
  }

  /// Returns the currently signed-in account if any.
  Future<GoogleSignInAccount?> silentSignIn() async {
    return await _googleSignIn.signInSilently();
  }
}

class GoogleSignInResult {
  final String email;
  final String displayName;
  final String? photoUrl;
  final String? idToken;
  final String? accessToken;

  const GoogleSignInResult({
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.idToken,
    this.accessToken,
  });
}

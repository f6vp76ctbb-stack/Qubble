/// The install referrer: the `referrer` of the Play listing link this install
/// came through, as Play keeps it for the app (lib/game/daily_invite.dart).
///
/// Google (developer.android.com/google/play/installreferrer/library): the
/// data "will be available for 90 days and won't change unless the
/// application is reinstalled", and the API is to be called once, on the
/// first run after the install. [AppBootstrap] asks on a new player's first
/// launch and not again once Play has answered.
///
/// Android only (MainActivity.kt reads it with Google's Install Referrer
/// library). Everywhere else, and whenever Play gives no answer, null.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The referrer Play answered with (empty or a search's tags for an install
/// that came through no shared link), or null when there was no answer.
typedef InstallReferrerReader = Future<String?> Function();

const MethodChannel _channel = MethodChannel('qubble/install_referrer');

/// How long a first start waits for Play. It waits alongside the store
/// connection and the rest of start-up, before the board opens.
const Duration installReferrerTimeout = Duration(seconds: 2);

Future<String?> readInstallReferrer() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
  try {
    return await _channel
        .invokeMethod<String>('get')
        .timeout(installReferrerTimeout);
  } catch (e) {
    // No Play Store on the device, an old one, or a slow one: a start like
    // any other.
    debugPrint('install referrer unavailable: $e');
    return null;
  }
}

/// No referrer by default (the web build, iOS, tests); main.dart hands in
/// [readInstallReferrer] on Android, as it does for Play Games.
final installReferrerProvider = Provider<InstallReferrerReader>(
  (ref) => () async => null,
);

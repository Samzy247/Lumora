import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../core/config.dart';

class ApiException implements Exception {
  ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class Api {
  Api._();
  static final instance = Api._();

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  String get uid => _auth.currentUser!.uid;

  /// The free server sleeps when idle. Ping it early so it is awake by the time
  /// the user finishes typing their number / OTP.
  static Future<void> warmUp() async {
    try {
      await http.get(Uri.parse('$apiBaseUrl/health')).timeout(const Duration(seconds: 90));
    } catch (_) {}
  }

  // ---- API server (PIN, Monnify) -----------------------------------------
  Future<Map<String, dynamic>> _call(String path, [Map<String, dynamic>? data]) async {
    if (!apiBaseUrl.startsWith('https://') || apiBaseUrl.contains('YOUR-SERVICE')) {
      throw ApiException('This build has no server address set (API_BASE_URL). Rebuild the app after setting it.');
    }
    try {
      final token = await _auth.currentUser!.getIdToken();
      final res = await http
          .post(
            Uri.parse('$apiBaseUrl$path'),
            headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
            body: jsonEncode(data ?? {}),
          )
          .timeout(const Duration(seconds: 90));
      final body = res.body.isEmpty ? <String, dynamic>{} : jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode >= 200 && res.statusCode < 300) return body;
      throw ApiException((body['error'] as String?) ?? 'Something went wrong. Try again.');
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('The server is waking up. Wait a minute and try again.');
    } on FormatException {
      throw ApiException('The server is waking up. Wait a minute and try again.');
    } on SocketException {
      throw ApiException('No internet connection.');
    } on http.ClientException {
      throw ApiException("Can't reach the server (${Uri.parse(apiBaseUrl).host}). Check your internet, then try again.");
    } catch (e) {
      throw ApiException('Something went wrong (${e.runtimeType}). Please try again.');
    }
  }

  Future<void> completeOnboarding({required String fullName, required String email, required String pin}) =>
      _call('/api/onboarding', {'fullName': fullName, 'email': email, 'pin': pin});

  Future<void> verifyPin(String pin) => _call('/api/verify-pin', {'pin': pin});

  Future<Map<String, dynamic>> createReservedAccount({String? bvn, String? nin}) =>
      _call('/api/reserved-account', {if (bvn != null) 'bvn': bvn, if (nin != null) 'nin': nin});

  // ---- Firestore (read-only from the app) ---------------------------------
  Stream<DocumentSnapshot<Map<String, dynamic>>> userStream() => _db.doc('users/$uid').snapshots();
  Stream<DocumentSnapshot<Map<String, dynamic>>> walletStream() => _db.doc('wallets/$uid').snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> transactionsStream({int limit = 50}) => _db
      .collection('transactions')
      .where('uid', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots();
}

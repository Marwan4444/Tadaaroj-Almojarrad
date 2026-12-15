import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// خدمة Supabase المبسطة — بدون تسجيل دخول مجهول (Anonymous Auth).
///
/// تُستخدم فقط لإرسال بيانات التثبيت مرة واحدة إلى جدول app_installations
/// عبر REST API مباشرة. لا ينشئ التطبيق session ولا يرتبط بمستخدم مجهول.
///
/// الدوال trackEvent و trackNameSearch موجودة للحفاظ على توافق الكود الحالي،
/// ولكنها لا ترسل أي بيانات للسيرفر (تقليل لاستهلاك الخطة المجانية).
class SupabaseService {
  SupabaseService._();

  static const String _url = String.fromEnvironment('SUPABASE_URL');
  static const String _publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  static const String _legacyAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  static String get _apiKey => _publishableKey.isNotEmpty
      ? _publishableKey.trim()
      : _legacyAnonKey.trim();

  static bool get isConfigured => _url.trim().isNotEmpty && _apiKey.isNotEmpty;

  /// إرسال بيانات التثبيت إلى جدول app_installations في Supabase.
  ///
  /// يُرسل مرة واحدة فقط عند أول تشغيل، ولا يُعاد إلا لو لم يكتمل الإرسال سابقاً.
  static Future<bool> sendInstallationData(Map<String, dynamic> data) async {
    if (!isConfigured) {
      debugPrint(
        'Supabase not configured: SUPABASE_URL or a public API key is missing',
      );
      return false;
    }

    final baseUrl = _url.trim().replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.parse('$baseUrl/rest/v1/app_installations');
    final headers = <String, String>{
      'apikey': _apiKey,
      'Content-Type': 'application/json',
      'Prefer': 'return=minimal',
    };

    // Legacy anon keys are JWTs. New publishable keys are not JWTs and belong
    // only in apikey; sending one as Bearer causes Supabase to reject the call.
    if (!_apiKey.startsWith('sb_publishable_')) {
      headers['Authorization'] = 'Bearer $_apiKey';
    }

    try {
      final response = await http
          .post(uri, headers: headers, body: jsonEncode(data))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 204) {
        debugPrint('Installation data sent to Supabase successfully');
        return true;
      } else if (response.statusCode == 409 &&
          response.body.contains('"code":"23505"')) {
        // The install row already exists (for example, the previous request
        // reached Supabase but its response was lost). No SELECT is required.
        debugPrint('Installation already exists in Supabase');
        return true;
      } else {
        debugPrint(
          'Supabase installation send failed: ${response.statusCode} ${response.body}',
        );
        return false;
      }
    } catch (error, stackTrace) {
      debugPrint('Supabase installation send error: $error');
      debugPrintStack(stackTrace: stackTrace);
      return false;
    }
  }

  /// إرسال البيانات في الخلفية مع التعامل مع أخطاء الشبكة دون تعطيل التطبيق.
  static Future<bool> sendInstallationDataSafe(
    Map<String, dynamic> data,
  ) async {
    try {
      return await sendInstallationData(data);
    } catch (_) {
      // Must never block or interrupt local app usage.
      return false;
    }
  }

  /// Updates only the display name for the given installation via a narrowly
  /// scoped RPC. The local row remains pending until Supabase confirms it.
  static Future<bool> updateInstallationDisplayName(
    String installId,
    String displayName,
  ) async {
    if (!isConfigured) return false;

    final baseUrl = _url.trim().replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.parse(
      '$baseUrl/rest/v1/rpc/update_installation_display_name',
    );
    final headers = <String, String>{
      'apikey': _apiKey,
      'Content-Type': 'application/json',
    };
    if (!_apiKey.startsWith('sb_publishable_')) {
      headers['Authorization'] = 'Bearer $_apiKey';
    }

    try {
      final response = await http
          .post(
            uri,
            headers: headers,
            body: jsonEncode({
              'p_install_id': installId,
              'p_display_name': displayName.trim(),
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        debugPrint(
          'Supabase display name sync failed: ${response.statusCode} ${response.body}',
        );
        return false;
      }

      final decoded = jsonDecode(response.body);
      if (decoded is bool) return decoded;
      if (decoded is List && decoded.isNotEmpty && decoded.first is bool) {
        return decoded.first as bool;
      }
      return false;
    } catch (error) {
      debugPrint('Supabase display name sync error: $error');
      return false;
    }
  }

  /// Reads only the access flag for this installation through a narrowly
  /// scoped RPC. Returns null when the server cannot provide a decision so the
  /// last locally cached decision remains in force.
  static Future<bool?> fetchInstallationBlocked(String installId) async {
    if (!isConfigured) return null;

    final baseUrl = _url.trim().replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.parse('$baseUrl/rest/v1/rpc/get_installation_access');
    final headers = <String, String>{
      'apikey': _apiKey,
      'Content-Type': 'application/json',
    };
    if (!_apiKey.startsWith('sb_publishable_')) {
      headers['Authorization'] = 'Bearer $_apiKey';
    }

    try {
      final response = await http
          .post(
            uri,
            headers: headers,
            body: jsonEncode({'p_install_id': installId}),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        debugPrint(
          'Supabase access check failed: ${response.statusCode} ${response.body}',
        );
        return null;
      }

      final decoded = jsonDecode(response.body);
      if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
        final value = decoded.first['is_blocked'];
        if (value is bool) return value;
      }
      // No row means the installation has not reached Supabase yet. Keep the
      // local status and retry after a later launch/resume.
      return null;
    } catch (error) {
      debugPrint('Supabase access check error: $error');
      return null;
    }
  }

  /// تعمل كإجراء فارغ للحفاظ على توافق الكود الحالي. لا تُرسل أي بيانات.
  static Future<void> trackEvent(String eventName) async {
    // لا تُرسل أحداث تحليلية لتقليل استهلاك الخطة المجانية.
  }

  /// تعمل كإجراء فارغ للحفاظ على توافق الكود الحالي. لا تُرسل أي بيانات.
  static Future<void> trackNameSearch() async {
    // لا تُرسل أحداث تحليلية لتقليل استهلاك الخطة المجانية.
  }
}

import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/blocked_call.dart';
import '../models/settings_model.dart';

class CallBlockerService {
  static final CallBlockerService instance = CallBlockerService._();
  CallBlockerService._();

  static const _channel = MethodChannel('com.shield.app/call_blocker');

  late SharedPreferences _prefs;
  ShieldSettings _settings = ShieldSettings();
  List<BlockedCall> _blockedCalls = [];

  ShieldSettings get settings => _settings;
  List<BlockedCall> get blockedCalls => _blockedCalls;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _settings = ShieldSettings.fromPrefs(_prefs);
    await _syncBlockedCallsFromNative();
    await _pushSettingsToNative();
  }

  Future<void> updateSettings(ShieldSettings settings) async {
    _settings = settings;
    _settings.saveToPrefs(_prefs);
    await _pushSettingsToNative();
  }

  Future<void> _pushSettingsToNative() async {
    try {
      await _channel.invokeMethod('updateSettings', {
        'blockScam': _settings.blockScam,
        'blockPromo': _settings.blockPromo,
        'blockRobo': _settings.blockRobo,
        'blockUnknown': _settings.blockUnknown,
        'shieldEnabled': _settings.shieldEnabled,
      });
    } catch (_) {}
  }

  Future<void> _syncBlockedCallsFromNative() async {
    try {
      final jsonStr = await _channel.invokeMethod<String>('getBlockedCallsFromNative');
      if (jsonStr != null && jsonStr != '[]') {
        final list = json.decode(jsonStr) as List;
        final nativeCalls = list.map((e) => BlockedCall.fromNativeJson(e)).toList();
        
        // Merge with existing Flutter-side calls
        final existing = _loadLocalBlockedCalls();
        final merged = [...nativeCalls, ...existing];
        merged.sort((a, b) => b.timestamp.compareTo(a.timestamp));
        _blockedCalls = merged.take(200).toList();
        _saveLocalBlockedCalls();
        
        // Clear native log after sync
        await _channel.invokeMethod('clearNativeBlockedCalls');
      } else {
        _blockedCalls = _loadLocalBlockedCalls();
      }
    } catch (_) {
      _blockedCalls = _loadLocalBlockedCalls();
    }
  }

  List<BlockedCall> _loadLocalBlockedCalls() {
    final jsonStr = _prefs.getString('local_blocked_calls') ?? '[]';
    final list = json.decode(jsonStr) as List;
    return list.map((e) => BlockedCall.fromJson(e)).toList();
  }

  void _saveLocalBlockedCalls() {
    final jsonStr = json.encode(_blockedCalls.map((c) => c.toJson()).toList());
    _prefs.setString('local_blocked_calls', jsonStr);
  }

  Future<void> refreshBlockedCalls() async {
    await _syncBlockedCallsFromNative();
  }

  void addToAllowlist(String number) {
    _settings.allowlist.add(number);
    _settings.saveToPrefs(_prefs);
  }

  void removeFromAllowlist(String number) {
    _settings.allowlist.remove(number);
    _settings.saveToPrefs(_prefs);
  }

  bool isInAllowlist(String number) => _settings.allowlist.contains(number);

  void deleteBlockedCall(String id) {
    _blockedCalls.removeWhere((c) => c.id == id);
    _saveLocalBlockedCalls();
  }

  void clearBlockedCalls() {
    _blockedCalls.clear();
    _saveLocalBlockedCalls();
  }

  Map<String, int> getStats() {
    final scam = _blockedCalls.where((c) => c.type == CallType.scam).length;
    final promo = _blockedCalls.where((c) => c.type == CallType.promo).length;
    final robo = _blockedCalls.where((c) => c.type == CallType.robocall).length;
    final unknown = _blockedCalls.where((c) => c.type == CallType.unknown).length;
    return {
      'scam': scam,
      'promo': promo,
      'robo': robo,
      'unknown': unknown,
      'total': scam + promo + robo + unknown,
    };
  }

  Future<bool> hasPermissions() async {
    try {
      return await _channel.invokeMethod<bool>('hasPermissions') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> requestPermissions() async {
    try {
      await _channel.invokeMethod('requestPermissions');
    } catch (_) {}
  }

  Future<bool> isDefaultScreeningApp() async {
    try {
      return await _channel.invokeMethod<bool>('isDefaultCallScreeningApp') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> requestDefaultScreeningApp() async {
    try {
      await _channel.invokeMethod('requestDefaultCallScreeningApp');
    } catch (_) {}
  }
}

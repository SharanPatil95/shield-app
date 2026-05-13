package com.shield.app

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Bundle
import android.telecom.TelecomManager
import android.content.Context
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.shield.app/call_blocker"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isDefaultCallScreeningApp" -> {
                    result.success(isDefaultCallScreeningApp())
                }
                "requestDefaultCallScreeningApp" -> {
                    requestDefaultCallScreeningApp()
                    result.success(null)
                }
                "hasPermissions" -> {
                    result.success(hasRequiredPermissions())
                }
                "requestPermissions" -> {
                    requestRequiredPermissions()
                    result.success(null)
                }
                "getBlockedCallsFromNative" -> {
                    val prefs = getSharedPreferences("shield_blocked_calls", Context.MODE_PRIVATE)
                    val json = prefs.getString("blocked_calls_json", "[]")
                    result.success(json)
                }
                "clearNativeBlockedCalls" -> {
                    val prefs = getSharedPreferences("shield_blocked_calls", Context.MODE_PRIVATE)
                    prefs.edit().remove("blocked_calls_json").apply()
                    result.success(null)
                }
                "updateSettings" -> {
                    val blockScam = call.argument<Boolean>("blockScam") ?: true
                    val blockPromo = call.argument<Boolean>("blockPromo") ?: true
                    val blockRobo = call.argument<Boolean>("blockRobo") ?: true
                    val blockUnknown = call.argument<Boolean>("blockUnknown") ?: false
                    val shieldEnabled = call.argument<Boolean>("shieldEnabled") ?: true

                    val prefs = getSharedPreferences("shield_settings", Context.MODE_PRIVATE)
                    prefs.edit()
                        .putBoolean("blockScam", blockScam)
                        .putBoolean("blockPromo", blockPromo)
                        .putBoolean("blockRobo", blockRobo)
                        .putBoolean("blockUnknown", blockUnknown)
                        .putBoolean("shieldEnabled", shieldEnabled)
                        .apply()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun isDefaultCallScreeningApp(): Boolean {
        val telecomManager = getSystemService(Context.TELECOM_SERVICE) as TelecomManager
        return packageName == telecomManager.defaultDialerPackage
    }

    private fun requestDefaultCallScreeningApp() {
        val telecomManager = getSystemService(Context.TELECOM_SERVICE) as TelecomManager
        val intent = Intent(TelecomManager.ACTION_CHANGE_DEFAULT_DIALER)
            .putExtra(TelecomManager.EXTRA_CHANGE_DEFAULT_DIALER_PACKAGE_NAME, packageName)
        startActivity(intent)
    }

    private fun hasRequiredPermissions(): Boolean {
        val perms = listOf(
            Manifest.permission.READ_PHONE_STATE,
            Manifest.permission.READ_CALL_LOG
        )
        return perms.all { ContextCompat.checkSelfPermission(this, it) == PackageManager.PERMISSION_GRANTED }
    }

    private fun requestRequiredPermissions() {
        ActivityCompat.requestPermissions(
            this,
            arrayOf(
                Manifest.permission.READ_PHONE_STATE,
                Manifest.permission.READ_CALL_LOG,
                Manifest.permission.ANSWER_PHONE_CALLS
            ),
            1001
        )
    }
}

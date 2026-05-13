package com.shield.app

import android.content.Context
import android.telecom.Call
import android.telecom.CallScreeningService
import android.util.Log
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.*

class ShieldCallScreeningService : CallScreeningService() {

    companion object {
        // Known scam area codes and patterns (India-focused + international)
        val SCAM_PREFIXES = setOf(
            "1800", "1900", // toll-free scam patterns
            "+1900", "+1800"
        )

        // Known promotional/telemarketing number patterns (India TRAI DND)
        // Numbers starting with 140 are telemarketers in India
        val PROMO_PREFIXES = setOf(
            "140", "1407", "1408", "1409",
            "0140", "+91140"
        )

        // Common robocall indicators
        val ROBO_PREFIXES = setOf(
            "000", "0000", "+000"
        )

        // Scam keywords that match known scam number databases
        val SCAM_NUMBER_PATTERNS = listOf(
            Regex("^\\+?1(800|888|877|866|855|844|833)\\d{7}$"), // US toll-free scam
            Regex("^140\\d+$"),           // India telemarketer prefix
            Regex("^\\+?91140\\d+$"),     // India telemarketer with country code
            Regex("^0+\\d{1,5}$"),        // Suspicious zero-padded numbers
        )
    }

    override fun onScreenCall(callDetails: Call.Details) {
        val prefs = getSharedPreferences("shield_settings", Context.MODE_PRIVATE)
        val shieldEnabled = prefs.getBoolean("shieldEnabled", true)

        if (!shieldEnabled) {
            // Shield off — allow all calls
            respondToCall(callDetails, CallResponse.Builder()
                .setDisallowCall(false)
                .build())
            return
        }

        val blockScam = prefs.getBoolean("blockScam", true)
        val blockPromo = prefs.getBoolean("blockPromo", true)
        val blockRobo = prefs.getBoolean("blockRobo", true)
        val blockUnknown = prefs.getBoolean("blockUnknown", false)

        val handle = callDetails.handle
        val phoneNumber = handle?.schemeSpecificPart ?: ""

        val classification = classifyCall(phoneNumber)

        val shouldBlock = when (classification) {
            CallType.SCAM -> blockScam
            CallType.PROMO -> blockPromo
            CallType.ROBOCALL -> blockRobo
            CallType.UNKNOWN -> blockUnknown
            CallType.SAFE -> false
        }

        if (shouldBlock) {
            logBlockedCall(phoneNumber, classification)
        }

        val response = CallResponse.Builder()
            .setDisallowCall(shouldBlock)
            .setRejectCall(shouldBlock)
            .setSilenceCall(shouldBlock)
            .setSkipNotification(shouldBlock)
            .build()

        respondToCall(callDetails, response)
    }

    private fun classifyCall(number: String): CallType {
        if (number.isBlank()) return CallType.UNKNOWN

        val cleaned = number.replace(Regex("[\\s\\-()]"), "")

        // Check scam patterns
        for (pattern in SCAM_NUMBER_PATTERNS) {
            if (pattern.containsMatchIn(cleaned)) return CallType.SCAM
        }

        // Check promo prefixes
        for (prefix in PROMO_PREFIXES) {
            if (cleaned.startsWith(prefix)) return CallType.PROMO
        }

        // Check robocall indicators
        for (prefix in ROBO_PREFIXES) {
            if (cleaned.startsWith(prefix)) return CallType.ROBOCALL
        }

        // Check scam prefixes
        for (prefix in SCAM_PREFIXES) {
            if (cleaned.startsWith(prefix)) return CallType.SCAM
        }

        // Very short or suspicious number lengths
        val digitsOnly = cleaned.replace(Regex("\\+"), "")
        if (digitsOnly.length < 7) return CallType.SCAM

        // All same digits = robocall
        if (digitsOnly.length > 4 && digitsOnly.all { it == digitsOnly[0] }) {
            return CallType.ROBOCALL
        }

        return CallType.SAFE
    }

    private fun logBlockedCall(number: String, type: CallType) {
        try {
            val prefs = getSharedPreferences("shield_blocked_calls", Context.MODE_PRIVATE)
            val existingJson = prefs.getString("blocked_calls_json", "[]")
            val arr = JSONArray(existingJson)

            val obj = JSONObject().apply {
                put("number", number)
                put("type", type.name)
                put("timestamp", System.currentTimeMillis())
                put("label", getLabelForType(type, number))
            }

            // Prepend new call, keep max 200
            val newArr = JSONArray()
            newArr.put(obj)
            for (i in 0 until minOf(arr.length(), 199)) {
                newArr.put(arr.get(i))
            }

            prefs.edit().putString("blocked_calls_json", newArr.toString()).apply()

            // Update counters
            val counterPrefs = getSharedPreferences("shield_counters", Context.MODE_PRIVATE)
            val key = "count_${type.name.lowercase()}"
            val current = counterPrefs.getInt(key, 0)
            counterPrefs.edit().putInt(key, current + 1).apply()

        } catch (e: Exception) {
            Log.e("Shield", "Failed to log blocked call", e)
        }
    }

    private fun getLabelForType(type: CallType, number: String): String {
        return when (type) {
            CallType.SCAM -> "Likely Scam"
            CallType.PROMO -> "Promotional"
            CallType.ROBOCALL -> "Robocall"
            CallType.UNKNOWN -> "Unknown"
            CallType.SAFE -> "Safe"
        }
    }
}

enum class CallType {
    SCAM, PROMO, ROBOCALL, UNKNOWN, SAFE
}

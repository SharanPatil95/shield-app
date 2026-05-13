package com.shield.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED) {
            Log.d("Shield", "Device booted — Shield call screening is active via system service registration")
            // CallScreeningService is registered with Android Telecom automatically
            // No manual restart needed — just log that the service is ready
        }
    }
}

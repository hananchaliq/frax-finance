package com.frax.finance.services

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.os.Build
import androidx.core.app.NotificationCompat
import com.frax.finance.model.SubscriptionItem
import com.frax.finance.model.formatIDR

object ReminderService {
    private const val CHANNEL_ID = "frax_bill_reminders"

    fun ensureChannel(context: Context) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Pengingat Tagihan Frax",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Notifikasi pengingat H-1 jatuh tempo langganan & tagihan"
            }
            context.getSystemService(NotificationManager::class.java)?.createNotificationChannel(channel)
        }
    }

    fun showScheduledConfirmation(context: Context, sub: SubscriptionItem) {
        ensureChannel(context)
        val dayBefore = if (sub.billingDay > 1) sub.billingDay - 1 else 28
        val notif = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentTitle("Pengingat Aktif: ${sub.name}")
            .setContentText("Frax akan mengingatkan setiap tgl $dayBefore (H-1) untuk ${formatIDR(sub.amount)}.")
            .setPriority(NotificationCompat.PRIORITY_DEFAULT)
            .build()
        try {
            context.getSystemService(NotificationManager::class.java)?.notify(sub.id.hashCode(), notif)
        } catch (_: SecurityException) {}
    }
}

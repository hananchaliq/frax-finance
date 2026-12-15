package com.frax.finance.services

import android.app.Notification
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.asSharedFlow

object FraxRealtimeBus {
    private val _events = MutableSharedFlow<Pair<ParsedMutasi, String>>(extraBufferCapacity = 32)
    val events = _events.asSharedFlow()

    fun emit(parsed: ParsedMutasi, raw: String) {
        _events.tryEmit(parsed to raw)
    }
}

/// Real-time Android NotificationListenerService capturing official push alerts from
/// BCA, Mandiri, BRI, BNI, Jago, GoPay, OVO, DANA, ShopeePay on-device.
class FraxNotificationListener : NotificationListenerService() {
    private val targetPackages = setOf(
        "com.bca", "com.bca.mybca.omni.android",
        "id.bmri.livin", "id.co.bri.brimo",
        "src.com.bni", "com.jago.digitalBanking",
        "com.gojek.app", "com.gojek.gopay",
        "ovo.id", "id.dana", "com.shopee.id", "com.shopeepay.id"
    )

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        val pkg = sbn?.packageName ?: return
        if (pkg !in targetPackages) return
        val extras = sbn.notification?.extras ?: return
        val title = extras.getString(Notification.EXTRA_TITLE) ?: ""
        val text = extras.getCharSequence(Notification.EXTRA_TEXT)?.toString() ?: ""
        val combined = "$title $text".trim()
        FraxParsers.parseMutasi(combined)?.let { parsed ->
            FraxRealtimeBus.emit(parsed, combined)
        }
    }
}

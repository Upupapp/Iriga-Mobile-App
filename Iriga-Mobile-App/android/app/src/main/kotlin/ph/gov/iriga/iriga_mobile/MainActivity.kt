package ph.gov.iriga.iriga_mobile

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // The channel push notifications arrive on (2026-10-15): named, so a
        // resident can find and adjust it in the phone's settings.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                "iriga_updates",
                "Request updates",
                NotificationManager.IMPORTANCE_HIGH,
            ).apply { description = "Updates on your requests, documents and account from the City of Iriga" }
            getSystemService(NotificationManager::class.java)?.createNotificationChannel(channel)
        }
    }
}

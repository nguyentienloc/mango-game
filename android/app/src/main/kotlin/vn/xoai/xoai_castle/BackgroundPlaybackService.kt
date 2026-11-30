package vn.xoai.xoai_castle

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.os.PowerManager
import android.util.Log

/**
 * Keeps the app (and so the story's WebView and the Dart session clock) running
 * while a story plays with the screen off: a foreground service of type
 * mediaPlayback with a quiet notification and a partial wake lock.
 *
 * Driven from Dart over the `xoai/background_playback` channel (MainActivity).
 * A service started with startForegroundService() that is brought down before
 * it calls startForeground() crashes the app, so: stopService() is never used
 * (the service stops itself, always after startForeground()), a running service
 * gets a new title by updating its notification instead of another start, and a
 * stop that comes while a start is on its way is left to onStartCommand.
 * Platform APIs only (no androidx).
 */
class BackgroundPlaybackService : Service() {
    companion object {
        private const val TAG = "BackgroundPlayback"
        private const val CHANNEL_ID = "story_playback"
        private const val NOTIFICATION_ID = 1001

        /** Safety cap for the wake lock; longer than any story sitting. */
        private const val WAKE_LOCK_TIMEOUT_MS = 3L * 60 * 60 * 1000

        // Main thread only (method channel calls and service callbacks).
        /** Whether Dart wants the service running. */
        private var wanted = false
        private var title = ""

        /** startForegroundService() was called and onStartCommand has not run yet. */
        private var startPending = false
        private var instance: BackgroundPlaybackService? = null

        /** Starts the service or updates its notification. False if Android refused. */
        fun start(context: Context, title: String): Boolean {
            wanted = true
            this.title = title
            if (startPending) return true
            val running = instance?.takeIf { it.foreground }
            if (running != null) {
                running.showNotification()
                return true
            }
            val intent = Intent(context, BackgroundPlaybackService::class.java)
            return try {
                startPending = true
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context.startForegroundService(intent)
                } else {
                    context.startService(intent)
                }
                true
            } catch (e: Exception) {
                // E.g. ForegroundServiceStartNotAllowedException (Android 12+) when
                // started from the background. The story may still play.
                Log.w(TAG, "start failed", e)
                startPending = false
                wanted = false
                false
            }
        }

        fun stop() {
            wanted = false
            if (!startPending) instance?.finish()
        }
    }

    private var foreground = false
    private var wakeLock: PowerManager.WakeLock? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        instance = this
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        startPending = false
        try {
            val notification = buildNotification()
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(NOTIFICATION_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK)
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
            foreground = true
        } catch (e: Exception) {
            Log.w(TAG, "startForeground failed", e)
            wanted = false
            finish()
            return START_NOT_STICKY
        }
        if (!wanted) {
            // stop() came while the start was on its way.
            finish()
            return START_NOT_STICKY
        }
        acquireWakeLock()
        return START_NOT_STICKY
    }

    /** The app was swiped away from recents: nothing is playing any more. */
    override fun onTaskRemoved(rootIntent: Intent?) {
        wanted = false
        if (!startPending) finish()
        super.onTaskRemoved(rootIntent)
    }

    override fun onDestroy() {
        releaseWakeLock()
        if (instance === this) instance = null
        super.onDestroy()
    }

    private fun finish() {
        foreground = false
        releaseWakeLock()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(Service.STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        stopSelf()
    }

    private fun acquireWakeLock() {
        if (wakeLock?.isHeld == true) return
        val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
        wakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "xoai:story").apply {
            setReferenceCounted(false)
            acquire(WAKE_LOCK_TIMEOUT_MS)
        }
    }

    private fun releaseWakeLock() {
        wakeLock?.let { if (it.isHeld) it.release() }
        wakeLock = null
    }

    private fun showNotification() {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.notify(NOTIFICATION_ID, buildNotification())
    }

    private fun buildNotification(): Notification {
        val open = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (manager.getNotificationChannel(CHANNEL_ID) == null) {
                val channel = NotificationChannel(CHANNEL_ID, "Kể chuyện", NotificationManager.IMPORTANCE_LOW).apply {
                    description = "Truyện đang phát khi tắt màn hình"
                    setSound(null, null)
                    enableVibration(false)
                    setShowBadge(false)
                }
                manager.createNotificationChannel(channel)
            }
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this).setPriority(Notification.PRIORITY_LOW).setSound(null).setVibrate(null)
        }
        return builder
            .setSmallIcon(android.R.drawable.ic_media_play)
            .setContentTitle("Đang kể chuyện… 🌙")
            .setContentText(title)
            .setContentIntent(open)
            .setOngoing(true)
            .setShowWhen(false)
            .setOnlyAlertOnce(true)
            .build()
    }
}

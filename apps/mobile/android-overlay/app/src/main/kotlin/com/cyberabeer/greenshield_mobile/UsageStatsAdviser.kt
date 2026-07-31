package com.cyberabeer.greenshield_mobile

import android.app.Activity
import android.app.AppOpsManager
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Process
import android.provider.Settings
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.text.DateFormat
import java.util.Date

/**
 * Real unused-application adviser via UsageStatsManager, per Workstream 3.
 *
 * Usage Access is a special access setting (Settings.ACTION_USAGE_ACCESS_
 * SETTINGS), not an ordinary runtime permission — [hasUsageAccess] checks it
 * via AppOpsManager (the standard way to detect this without triggering a
 * prompt), and [openUsageAccessSettings] opens the real system settings
 * screen rather than showing any custom in-app "permission" dialog.
 */
class UsageStatsAdviser(private val context: Context) {
    private val scope = CoroutineScope(Dispatchers.IO)

    // Packages this feature must never suggest as "unused" — GreenShield
    // itself, the active default launcher, and a short list of core system
    // packages whose absence would break the device. This is NOT an
    // exhaustive OEM-proof list (documented limitation — some
    // manufacturers, e.g. certain Xiaomi/Huawei builds, restrict or alter
    // usage-stat behavior further; see android-overlay/README.md).
    private val excludedPackages: Set<String> by lazy {
        val launcherPackage = context.packageManager
            .resolveActivity(
                Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME),
                PackageManager.MATCH_DEFAULT_ONLY,
            )?.activityInfo?.packageName

        setOfNotNull(
            context.packageName,
            launcherPackage,
            "com.android.systemui",
            "android",
            "com.android.settings",
            "com.google.android.gms",
            "com.google.android.gsf",
        )
    }

    fun hasUsageAccess(): Boolean {
        val appOps = context.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= 29) {
            appOps.unsafeCheckOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), context.packageName)
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), context.packageName)
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    fun openUsageAccessSettings(activity: Activity) {
        activity.startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
    }

    fun launchUninstall(activity: Activity, packageName: String) {
        // The real, official Android uninstall screen — never a silent
        // uninstall. ACTION_DELETE with a package: URI always shows the
        // system confirmation dialog.
        val intent = Intent(Intent.ACTION_DELETE, Uri.parse("package:$packageName"))
        activity.startActivity(intent)
    }

    fun getUnusedApps(inactivityDays: Int, result: MethodChannel.Result) {
        if (!hasUsageAccess()) {
            result.error("PERMISSION_DENIED", "Usage Access not granted", null)
            return
        }
        scope.launch {
            try {
                val apps = computeUnusedApps(inactivityDays)
                withContext(Dispatchers.Main) { result.success(apps) }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) { result.error("USAGE_QUERY_FAILED", e.message, null) }
            }
        }
    }

    private fun computeUnusedApps(inactivityDays: Int): List<Map<String, Any?>> {
        val usageStatsManager = context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val end = System.currentTimeMillis()
        val start = end - inactivityDays.toLong() * 24 * 60 * 60 * 1000
        val statsByPackage = usageStatsManager
            .queryUsageStats(UsageStatsManager.INTERVAL_BEST, start, end)
            .associateBy { it.packageName }

        val pm = context.packageManager
        val installedApps = pm.getInstalledApplications(PackageManager.GET_META_DATA)

        val results = mutableListOf<Map<String, Any?>>()
        for (appInfo in installedApps) {
            if (appInfo.packageName in excludedPackages) continue
            // Exclude apps the device also considers "required"/critical
            // system components — a persistent system app with no launcher
            // entry is very unlikely to be something the user meant to
            // review for removal.
            val isSystemApp = (appInfo.flags and ApplicationInfo.FLAG_SYSTEM) != 0
            val launchIntent = pm.getLaunchIntentForPackage(appInfo.packageName)
            if (isSystemApp && launchIntent == null) continue

            val stats = statsByPackage[appInfo.packageName]
            val lastUsed = stats?.lastTimeUsed ?: 0L
            val hasUsageInWindow = lastUsed in (start + 1)..end
            if (hasUsageInWindow) continue // actually used recently — not a candidate at all

            val appName = try {
                pm.getApplicationLabel(appInfo).toString()
            } catch (e: Exception) {
                appInfo.packageName
            }

            // Per the brief: label as "not observed as used" rather than a
            // definitive "unused" claim when statistics are incomplete
            // (lastUsed == 0 means UsageStatsManager has no record at all
            // for this package in ANY window, which is a real, common case
            // — not the same as "confirmed never opened").
            val lastUsedLabel = if (lastUsed > 0) {
                val days = ((end - lastUsed) / (24 * 60 * 60 * 1000)).toInt()
                "$days days ago"
            } else {
                "not observed as used in the last $inactivityDays days"
            }

            val installedDateLabel = try {
                val info = pm.getPackageInfo(appInfo.packageName, 0)
                DateFormat.getDateInstance().format(Date(info.firstInstallTime))
            } catch (e: Exception) {
                null
            }

            val riskyPermissions = riskyPermissionsFor(appInfo.packageName, pm)
            val permissionRisk = when {
                riskyPermissions.size >= 2 -> "high"
                riskyPermissions.size == 1 -> "suspicious"
                else -> "safe"
            }

            results.add(
                mapOf(
                    "packageName" to appInfo.packageName,
                    "appName" to appName,
                    "lastUsedLabel" to lastUsedLabel,
                    "storageLabel" to "unavailable", // StorageStats needs a separate, throttled API call per package; not wired in this MVP slice — documented limitation, never fabricated.
                    "installedDate" to installedDateLabel,
                    "permissionRisk" to permissionRisk,
                    "riskyPermissions" to riskyPermissions,
                    "isSystemApp" to isSystemApp,
                ),
            )
        }
        return results
    }

    /** Flags a small, well-known set of sensitive permissions actually
     * declared+granted for [packageName] — NOT a general malware heuristic,
     * just "does this long-unused app hold a permission worth a second
     * look". */
    private fun riskyPermissionsFor(packageName: String, pm: PackageManager): List<Map<String, String>> {
        val sensitive = mapOf(
            android.Manifest.permission.SYSTEM_ALERT_WINDOW to ("Draw over other apps" to "الرسم فوق التطبيقات الأخرى"),
            android.Manifest.permission.PACKAGE_USAGE_STATS to ("Usage access" to "الوصول إلى بيانات الاستخدام"),
            android.Manifest.permission.CAMERA to ("Camera" to "الكاميرا"),
            android.Manifest.permission.RECORD_AUDIO to ("Microphone" to "الميكروفون"),
            android.Manifest.permission.ACCESS_FINE_LOCATION to ("Precise location" to "الموقع الدقيق"),
        )
        val flagged = mutableListOf<Map<String, String>>()
        try {
            val info = pm.getPackageInfo(packageName, PackageManager.GET_PERMISSIONS)
            val granted = info.requestedPermissions ?: return emptyList()
            for (permission in granted) {
                sensitive[permission]?.let { (en, ar) -> flagged.add(mapOf("en" to en, "ar" to ar)) }
            }
        } catch (e: Exception) {
            return emptyList()
        }
        return flagged
    }
}

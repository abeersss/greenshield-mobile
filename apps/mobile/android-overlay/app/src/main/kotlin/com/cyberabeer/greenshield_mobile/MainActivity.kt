package com.cyberabeer.greenshield_mobile

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** Registers the three platform channels the real-Android-MVP milestone's
 * Real* Dart repositories call into (see
 * lib/data/real_clean_repository.dart). Each channel delegates to its own
 * dedicated Kotlin class rather than handling everything inline here, so
 * each concern (media, contacts, usage stats) stays independently testable
 * and reviewable. */
class MainActivity : FlutterActivity() {
    private val mediaChannelName = "com.greenshield.mobile/media"
    private val contactsChannelName = "com.greenshield.mobile/contacts"
    private val usageChannelName = "com.greenshield.mobile/usage"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val photoScanner = PhotoDuplicateScanner(applicationContext)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, mediaChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "scanExactDuplicates" -> photoScanner.scanExactDuplicates(result)
                    "scanSimilarPhotos" -> photoScanner.scanSimilarPhotos(result)
                    "deletePhotos" -> {
                        @Suppress("UNCHECKED_CAST")
                        val ids = call.argument<List<String>>("photoIds") ?: emptyList()
                        photoScanner.deletePhotos(this, ids, result)
                    }
                    else -> result.notImplemented()
                }
            }

        val contactsScanner = ContactsScanner(applicationContext)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, contactsChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "scanDuplicateContacts" -> contactsScanner.scanDuplicateContacts(result)
                    "confirmMerge" -> {
                        val pairId = call.argument<String>("pairId") ?: ""
                        contactsScanner.confirmMerge(pairId, result)
                    }
                    else -> result.notImplemented()
                }
            }

        val usageAdviser = UsageStatsAdviser(applicationContext)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, usageChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasUsageAccess" -> result.success(usageAdviser.hasUsageAccess())
                    "getUnusedApps" -> {
                        val days = call.argument<Int>("inactivityDays") ?: 30
                        usageAdviser.getUnusedApps(days, result)
                    }
                    "openUsageAccessSettings" -> {
                        usageAdviser.openUsageAccessSettings(this)
                        result.success(null)
                    }
                    "launchUninstall" -> {
                        val packageName = call.argument<String>("packageName") ?: ""
                        usageAdviser.launchUninstall(this, packageName)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}

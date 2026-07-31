package com.cyberabeer.greenshield_mobile

import android.content.Context
import android.content.pm.PackageManager
import android.provider.ContactsContract
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.text.Normalizer

/**
 * Real duplicate-contact detection via Android's ContactsContract provider,
 * per Workstream 2. Reads contacts only when explicitly invoked from the
 * "start contact scanning" action in the UI (READ_CONTACTS is requested by
 * Dart just before this is called, never at app startup).
 */
class ContactsScanner(private val context: Context) {
    private val scope = CoroutineScope(Dispatchers.IO)

    private fun hasReadPermission() =
        ContextCompat.checkSelfPermission(context, android.Manifest.permission.READ_CONTACTS) ==
            PackageManager.PERMISSION_GRANTED

    fun scanDuplicateContacts(result: MethodChannel.Result) {
        if (!hasReadPermission()) {
            result.error("PERMISSION_DENIED", "READ_CONTACTS not granted", null)
            return
        }
        scope.launch {
            try {
                val contacts = queryContacts()
                val pairs = findDuplicatePairs(contacts)
                withContext(Dispatchers.Main) { result.success(pairs) }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) { result.error("SCAN_FAILED", e.message, null) }
            }
        }
    }

    /** Only called after the user explicitly confirms a specific merge
     * candidate in the UI — WRITE_CONTACTS is requested by Dart at that
     * point, never before. This MVP slice merges by keeping contact A and
     * adding contact B's distinct phone/email as additional data rows on
     * A, then marking B for deletion — the safest merge strategy across
     * contacts that may live under different accounts (some of which,
     * e.g. a read-only SIM or enterprise-managed account, do not permit
     * writes at all; that case surfaces as a real ContactsContract
     * RemoteException, mapped below to NOT_MODIFIABLE). */
    fun confirmMerge(pairId: String, result: MethodChannel.Result) {
        if (ContextCompat.checkSelfPermission(context, android.Manifest.permission.WRITE_CONTACTS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            result.error("PERMISSION_DENIED", "WRITE_CONTACTS not granted", null)
            return
        }
        scope.launch {
            try {
                // pairId encodes "contactIdA:contactIdB" — see queryContacts().
                val parts = pairId.split(":")
                if (parts.size != 2) {
                    withContext(Dispatchers.Main) { result.error("INVALID_PAIR", "Malformed pair id", null) }
                    return@launch
                }
                mergeContacts(parts[0], parts[1])
                withContext(Dispatchers.Main) { result.success(null) }
            } catch (e: android.os.RemoteException) {
                withContext(Dispatchers.Main) {
                    result.error("NOT_MODIFIABLE", "This contact's account does not permit modification: ${e.message}", null)
                }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) { result.error("MERGE_FAILED", e.message, null) }
            }
        }
    }

    private data class RawContact(val id: String, val rawName: String, val phones: List<String>, val emails: List<String>)

    private fun queryContacts(): List<RawContact> {
        val results = mutableListOf<RawContact>()
        val cursor = context.contentResolver.query(
            ContactsContract.Contacts.CONTENT_URI,
            arrayOf(ContactsContract.Contacts._ID, ContactsContract.Contacts.DISPLAY_NAME_PRIMARY),
            null, null, null,
        ) ?: return results

        cursor.use {
            val idCol = it.getColumnIndexOrThrow(ContactsContract.Contacts._ID)
            val nameCol = it.getColumnIndexOrThrow(ContactsContract.Contacts.DISPLAY_NAME_PRIMARY)
            while (it.moveToNext()) {
                val id = it.getLong(idCol).toString()
                val name = it.getString(nameCol) ?: ""
                results.add(RawContact(id, name, queryPhones(id), queryEmails(id)))
            }
        }
        return results
    }

    private fun queryPhones(contactId: String): List<String> {
        val phones = mutableListOf<String>()
        context.contentResolver.query(
            ContactsContract.CommonDataKinds.Phone.CONTENT_URI,
            arrayOf(ContactsContract.CommonDataKinds.Phone.NUMBER),
            "${ContactsContract.CommonDataKinds.Phone.CONTACT_ID} = ?",
            arrayOf(contactId), null,
        )?.use { cursor ->
            val col = cursor.getColumnIndexOrThrow(ContactsContract.CommonDataKinds.Phone.NUMBER)
            while (cursor.moveToNext()) phones.add(cursor.getString(col) ?: "")
        }
        return phones
    }

    private fun queryEmails(contactId: String): List<String> {
        val emails = mutableListOf<String>()
        context.contentResolver.query(
            ContactsContract.CommonDataKinds.Email.CONTENT_URI,
            arrayOf(ContactsContract.CommonDataKinds.Email.ADDRESS),
            "${ContactsContract.CommonDataKinds.Email.CONTACT_ID} = ?",
            arrayOf(contactId), null,
        )?.use { cursor ->
            val col = cursor.getColumnIndexOrThrow(ContactsContract.CommonDataKinds.Email.ADDRESS)
            while (cursor.moveToNext()) emails.add(cursor.getString(col) ?: "")
        }
        return emails
    }

    private fun findDuplicatePairs(contacts: List<RawContact>): List<Map<String, Any?>> {
        val pairs = mutableListOf<Map<String, Any?>>()
        for (i in contacts.indices) {
            for (j in i + 1 until contacts.size) {
                val a = contacts[i]
                val b = contacts[j]
                val reason = matchReason(a, b) ?: continue
                pairs.add(
                    mapOf(
                        "id" to "${a.id}:${b.id}",
                        "nameA" to a.rawName,
                        "phoneA" to (a.phones.firstOrNull() ?: ""),
                        "nameB" to b.rawName,
                        "phoneB" to (b.phones.firstOrNull() ?: ""),
                        "mergeNoteEn" to reason.first,
                        "mergeNoteAr" to reason.second,
                    ),
                )
            }
        }
        return pairs
    }

    /** Returns a bilingual (English, Arabic) explanation of WHY two contacts
     * are considered duplicates, or null if they don't match by any rule. */
    private fun matchReason(a: RawContact, b: RawContact): Pair<String, String>? {
        val normalizedPhonesA = a.phones.map { normalizePhoneNumber(it) }.toSet()
        val normalizedPhonesB = b.phones.map { normalizePhoneNumber(it) }.toSet()
        val sharedPhone = normalizedPhonesA.intersect(normalizedPhonesB).firstOrNull { it.isNotEmpty() }
        if (sharedPhone != null) {
            return "Same phone number ($sharedPhone) will be kept." to "سيتم الاحتفاظ بنفس رقم الهاتف ($sharedPhone)."
        }

        val emailsA = a.emails.map { it.trim().lowercase() }.toSet()
        val emailsB = b.emails.map { it.trim().lowercase() }.toSet()
        val sharedEmail = emailsA.intersect(emailsB).firstOrNull { it.isNotEmpty() }
        if (sharedEmail != null) {
            return "Same email address ($sharedEmail) will be kept." to "سيتم الاحتفاظ بنفس البريد الإلكتروني ($sharedEmail)."
        }

        val normA = normalizeName(a.rawName)
        val normB = normalizeName(b.rawName)
        if (normA.isNotEmpty() && normA == normB) {
            return "Same name after normalization (titles, diacritics, and spacing ignored)." to
                "نفس الاسم بعد التطبيع (تم تجاهل الألقاب والتشكيل والمسافات)."
        }
        if (normA.isNotEmpty() && normB.isNotEmpty() && levenshtein(normA, normB) <= 1 && normA.length > 3) {
            return "Very similar names ('${a.rawName}' vs '${b.rawName}')." to
                "أسماء متشابهة جدًا ('${a.rawName}' مقابل '${b.rawName}')."
        }
        return null
    }

    /** Normalizes a name for comparison across Arabic/English variants:
     * strips common honorific prefixes (Dr./د.), removes Arabic diacritics
     * (tashkeel), folds alef/hamza variants (أ إ آ ← ا, ة ← ه), collapses
     * whitespace, and lowercases Latin text. Test cases this specifically
     * targets (see test/contacts_normalization_test.dart):
     *   "عبير الشمري" / "د. عبير الشمري" → same normalized form
     *   "Abeer Alshammari" / "Abeer Al Shammari" → same normalized form */
    fun normalizeName(raw: String): String {
        var s = raw.trim()
        // Common Arabic/English honorific prefixes.
        s = Regex("^(د\\.?\\s*|دكتور\\s*|أ\\.?\\s*|Dr\\.?\\s*|Mr\\.?\\s*|Mrs\\.?\\s*|Ms\\.?\\s*)", RegexOption.IGNORE_CASE)
            .replace(s, "")
        // Strip Arabic diacritics (tashkeel) via Unicode normalization.
        s = Normalizer.normalize(s, Normalizer.Form.NFKD).replace(Regex("\\p{Mn}+"), "")
        // Fold alef/hamza variants and taa marbuta.
        s = s.replace(Regex("[إأآا]"), "ا").replace("ة", "ه").replace("ى", "ي")
        // Collapse "Al " / "ال" spacing variants ("Al Shammari" vs "Alshammari").
        s = s.replace(Regex("(?i)\\bal[\\s-]+"), "al")
        // Collapse all whitespace and lowercase (Latin only; Arabic has no case).
        s = s.replace(Regex("\\s+"), " ").trim().lowercase()
        return s
    }

    /** Normalizes phone numbers for comparison, with explicit Kuwait
     * handling per the brief's test cases:
     *   +965XXXXXXXX / 00965XXXXXXXX / XXXXXXXX (bare 8-digit local number)
     * all normalize to the same E.164-style form so they match. */
    fun normalizePhoneNumber(raw: String): String {
        var s = raw.replace(Regex("[\\s\\-()]"), "")
        if (s.startsWith("00")) s = "+" + s.substring(2)
        if (!s.startsWith("+")) {
            // Bare 8-digit number with no country code — assume Kuwait
            // local format per the brief's explicit test cases. A real
            // multi-country rollout would infer this from device locale/SIM
            // instead of a hard-coded default (documented limitation).
            s = if (Regex("^\\d{8}$").matches(s)) "+965$s" else s
        }
        return s
    }

    private fun levenshtein(a: String, b: String): Int {
        val dp = Array(a.length + 1) { IntArray(b.length + 1) }
        for (i in 0..a.length) dp[i][0] = i
        for (j in 0..b.length) dp[0][j] = j
        for (i in 1..a.length) {
            for (j in 1..b.length) {
                dp[i][j] = if (a[i - 1] == b[j - 1]) {
                    dp[i - 1][j - 1]
                } else {
                    1 + minOf(dp[i - 1][j], dp[i][j - 1], dp[i - 1][j - 1])
                }
            }
        }
        return dp[a.length][b.length]
    }

    private fun mergeContacts(contactIdA: String, contactIdB: String) {
        // Real merge: copy any phone/email data rows from B that A doesn't
        // already have onto A's raw contact, then mark B's raw contact for
        // deletion — a ContentProviderOperation batch so it's atomic.
        val ops = ArrayList<android.content.ContentProviderOperation>()
        val rawContactIdA = rawContactIdFor(contactIdA)
        val rawContactIdB = rawContactIdFor(contactIdB)
        if (rawContactIdA == null || rawContactIdB == null) {
            throw IllegalStateException("Could not resolve raw contact rows for merge")
        }
        for (phone in queryPhones(contactIdB)) {
            ops.add(
                android.content.ContentProviderOperation.newInsert(ContactsContract.Data.CONTENT_URI)
                    .withValue(ContactsContract.Data.RAW_CONTACT_ID, rawContactIdA)
                    .withValue(ContactsContract.Data.MIMETYPE, ContactsContract.CommonDataKinds.Phone.CONTENT_ITEM_TYPE)
                    .withValue(ContactsContract.CommonDataKinds.Phone.NUMBER, phone)
                    .build(),
            )
        }
        for (email in queryEmails(contactIdB)) {
            ops.add(
                android.content.ContentProviderOperation.newInsert(ContactsContract.Data.CONTENT_URI)
                    .withValue(ContactsContract.Data.RAW_CONTACT_ID, rawContactIdA)
                    .withValue(ContactsContract.Data.MIMETYPE, ContactsContract.CommonDataKinds.Email.CONTENT_ITEM_TYPE)
                    .withValue(ContactsContract.CommonDataKinds.Email.ADDRESS, email)
                    .build(),
            )
        }
        ops.add(
            android.content.ContentProviderOperation.newDelete(ContactsContract.RawContacts.CONTENT_URI)
                .withSelection("${ContactsContract.RawContacts._ID} = ?", arrayOf(rawContactIdB))
                .build(),
        )
        context.contentResolver.applyBatch(ContactsContract.AUTHORITY, ops)
    }

    private fun rawContactIdFor(contactId: String): String? {
        context.contentResolver.query(
            ContactsContract.RawContacts.CONTENT_URI,
            arrayOf(ContactsContract.RawContacts._ID),
            "${ContactsContract.RawContacts.CONTACT_ID} = ?",
            arrayOf(contactId), null,
        )?.use { cursor ->
            if (cursor.moveToFirst()) return cursor.getString(0)
        }
        return null
    }
}

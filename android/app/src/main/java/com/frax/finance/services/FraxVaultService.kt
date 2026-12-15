package com.frax.finance.services

import android.content.Context
import android.util.Base64
import androidx.security.crypto.EncryptedSharedPreferences
import androidx.security.crypto.MasterKey
import com.frax.finance.model.*
import org.json.JSONArray
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import java.security.MessageDigest
import java.security.SecureRandom
import java.util.UUID
import javax.crypto.Cipher
import javax.crypto.Mac
import javax.crypto.spec.GCMParameterSpec
import javax.crypto.spec.SecretKeySpec

class FraxVaultService(context: Context) {
    private val masterKey = MasterKey.Builder(context)
        .setKeyScheme(MasterKey.KeyScheme.AES256_GCM)
        .build()

    private val prefs = EncryptedSharedPreferences.create(
        context,
        "frax_secure_vault",
        masterKey,
        EncryptedSharedPreferences.PrefKeyEncryptionScheme.AES256_SIV,
        EncryptedSharedPreferences.PrefValueEncryptionScheme.AES256_GCM
    )

    fun hashPassword(password: String, salt: String): String {
        val digest = MessageDigest.getInstance("SHA-256").digest("$salt::$password".toByteArray())
        return digest.joinToString("") { "%02x".format(it) }
    }

    fun register(email: String, name: String, password: String): FraxUserSession {
        val clean = email.trim().lowercase()
        val session = FraxUserSession(
            email = clean,
            displayName = name.ifBlank { "Frax Member" },
            passwordHash = hashPassword(password, clean),
            vaultId = UUID.randomUUID().toString()
        )
        saveSession(session)
        return session
    }

    fun login(email: String, password: String): FraxUserSession? {
        val clean = email.trim().lowercase()
        val existing = currentSession() ?: return null
        return if (existing.email == clean && existing.passwordHash == hashPassword(password, clean)) existing else null
    }

    fun currentSession(): FraxUserSession? {
        val raw = prefs.getString("session", null) ?: return null
        return try {
            val obj = JSONObject(raw)
            FraxUserSession(obj.getString("email"), obj.getString("displayName"), obj.getString("passwordHash"), obj.getString("vaultId"))
        } catch (_: Exception) { null }
    }

    private fun saveSession(s: FraxUserSession) {
        val obj = JSONObject()
            .put("email", s.email)
            .put("displayName", s.displayName)
            .put("passwordHash", s.passwordHash)
            .put("vaultId", s.vaultId)
        prefs.edit().putString("session", obj.toString()).apply()
    }

    fun logout() {
        prefs.edit().remove("session").apply()
    }

    fun saveApiConfig(endpoint: String, token: String, hmacSecret: String) {
        prefs.edit()
            .putString("api_endpoint", endpoint.trim())
            .apply {
                if (token.isNotEmpty()) putString("api_token", token)
                if (hmacSecret.isNotEmpty()) putString("api_hmac", hmacSecret)
            }.apply()
    }

    fun getApiEndpoint(): String = prefs.getString("api_endpoint", "") ?: ""
    fun hasApiToken(): Boolean = !prefs.getString("api_token", "").isNullOrEmpty()

    fun saveCloudConfig(url: String, apiKey: String) {
        prefs.edit().putString("cloud_url", url.trim()).apply {
            if (apiKey.isNotEmpty()) putString("cloud_key", apiKey.trim())
        }.apply()
    }

    fun getCloudUrl(): String = prefs.getString("cloud_url", "") ?: ""

    fun saveVaultJson(email: String, json: String) {
        prefs.edit().putString("vault_${email.replace("@", "_")}", json).apply()
    }

    fun loadVaultJson(email: String): String? = prefs.getString("vault_${email.replace("@", "_")}", null)

    /// Cross-platform AES-GCM vault export compatible with iOS `FRAX1:` format
    fun exportEncryptedToken(plainJson: String, passphrase: String): String? {
        return try {
            val keyBytes = MessageDigest.getInstance("SHA-256").digest("FRAX-VAULT-$passphrase".toByteArray())
            val nonce = ByteArray(12).also { SecureRandom().nextBytes(it) }
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            cipher.init(Cipher.ENCRYPT_MODE, SecretKeySpec(keyBytes, "AES"), GCMParameterSpec(128, nonce))
            val encrypted = cipher.doFinal(plainJson.toByteArray())
            val combined = nonce + encrypted
            "FRAX1:" + Base64.encodeToString(combined, Base64.NO_WRAP)
        } catch (_: Exception) { null }
    }

    fun importEncryptedToken(token: String, passphrase: String): String? {
        val clean = token.trim()
        if (!clean.startsWith("FRAX1:")) return null
        return try {
            val combined = Base64.decode(clean.removePrefix("FRAX1:"), Base64.DEFAULT)
            val nonce = combined.copyOfRange(0, 12)
            val cipherBytes = combined.copyOfRange(12, combined.size)
            val keyBytes = MessageDigest.getInstance("SHA-256").digest("FRAX-VAULT-$passphrase".toByteArray())
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            cipher.init(Cipher.DECRYPT_MODE, SecretKeySpec(keyBytes, "AES"), GCMParameterSpec(128, nonce))
            String(cipher.doFinal(cipherBytes))
        } catch (_: Exception) { null }
    }

    fun syncApiBlocking(): List<ParsedMutasi> {
        val endpoint = getApiEndpoint()
        if (!endpoint.startsWith("https://")) return emptyList()
        return try {
            val conn = (URL(endpoint).openConnection() as HttpURLConnection).apply {
                requestMethod = "GET"
                connectTimeout = 12000
                readTimeout = 12000
                val token = prefs.getString("api_token", "") ?: ""
                if (token.isNotEmpty()) setRequestProperty("Authorization", "Bearer $token")
                val ts = (System.currentTimeMillis() / 1000).toString()
                setRequestProperty("X-Timestamp", ts)
                val sec = prefs.getString("api_hmac", "") ?: ""
                if (sec.isNotEmpty()) {
                    val mac = Mac.getInstance("HmacSHA256")
                    mac.init(SecretKeySpec(sec.toByteArray(), "HmacSHA256"))
                    val sig = mac.doFinal(ts.toByteArray()).joinToString("") { "%02x".format(it) }
                    setRequestProperty("X-Signature", sig)
                }
            }
            if (conn.responseCode !in 200..299) return emptyList()
            val body = conn.inputStream.bufferedReader().readText()
            val arr = JSONArray(body)
            val out = mutableListOf<ParsedMutasi>()
            for (i in 0 until arr.length()) {
                val obj = arr.getJSONObject(i)
                val raw = obj.optString("raw", "")
                if (raw.isNotEmpty()) {
                    FraxParsers.parseMutasi(raw)?.let { out.add(it) }
                } else if (obj.has("amount")) {
                    val inst = obj.optString("institution", "Akun")
                    val merch = obj.optString("merchant", "API Sync")
                    val type = if (obj.optString("type").lowercase() in listOf("income", "cr")) TransactionType.INCOME else TransactionType.EXPENSE
                    out.add(ParsedMutasi(inst, merch, obj.getDouble("amount"), type, obj.optString("category", "API Sync")))
                }
            }
            out
        } catch (_: Exception) { emptyList() }
    }
}

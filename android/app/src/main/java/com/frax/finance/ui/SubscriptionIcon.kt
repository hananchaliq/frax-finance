package com.frax.finance.ui

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Bolt
import androidx.compose.material.icons.filled.WaterDrop
import androidx.compose.material.icons.filled.Wifi
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.net.URL

object SubscriptionIconResolver {
    private val cache = mutableMapOf<String, Bitmap>()
    private val domainMap = mapOf(
        "chatgpt" to "openai.com",
        "openai" to "openai.com",
        "claude" to "anthropic.com",
        "gemini" to "gemini.google.com",
        "github" to "github.com",
        "netflix" to "netflix.com",
        "spotify" to "spotify.com",
        "youtube" to "youtube.com",
        "disney" to "disneyplus.com",
        "icloud" to "icloud.com",
        "apple" to "apple.com",
        "google" to "google.com",
        "notion" to "notion.so",
        "figma" to "figma.com",
        "canva" to "canva.com",
        "adobe" to "adobe.com",
        "biznet" to "biznetnetworks.com",
        "indihome" to "indihome.co.id"
    )

    fun resolveUtilityIcon(name: String, provider: String = ""): ImageVector? {
        val lower = "$name $provider".lowercase()
        return when {
            lower.contains("pln") || lower.contains("listrik") -> Icons.Default.Bolt
            lower.contains("pdam") || lower.contains("air") -> Icons.Default.WaterDrop
            lower.contains("wifi") || lower.contains("internet") -> Icons.Default.Wifi
            else -> null
        }
    }

    fun resolveUrl(name: String, provider: String = ""): String? {
        if (resolveUtilityIcon(name, provider) != null) return null
        val lower = "$name $provider".lowercase()
        val domain = domainMap.entries.firstOrNull { lower.contains(it.key) }?.value
            ?: "${name.lowercase().filter { it.isLetterOrDigit() }.ifEmpty { "app" }}.com"
        return "https://www.google.com/s2/favicons?sz=128&domain=$domain"
    }

    suspend fun loadBitmap(url: String): Bitmap? {
        cache[url]?.let { return it }
        return withContext(Dispatchers.IO) {
            try {
                val stream = URL(url).openStream()
                val bmp = BitmapFactory.decodeStream(stream)
                if (bmp != null) cache[url] = bmp
                bmp
            } catch (_: Exception) { null }
        }
    }
}

@Composable
fun SubscriptionBrandIcon(
    name: String,
    provider: String = "",
    accentHex: Long,
    size: Dp = 36.dp
) {
    val utilityIcon = remember(name, provider) { SubscriptionIconResolver.resolveUtilityIcon(name, provider) }
    val url = remember(name, provider) { SubscriptionIconResolver.resolveUrl(name, provider) }
    var bitmap by remember(url) { mutableStateOf<Bitmap?>(null) }

    LaunchedEffect(url) {
        if (url != null) bitmap = SubscriptionIconResolver.loadBitmap(url)
    }

    if (utilityIcon != null) {
        Box(
            modifier = Modifier
                .size(size)
                .clip(RoundedCornerShape(size * 0.28f))
                .background(Color(accentHex)),
            contentAlignment = Alignment.Center
        ) {
            Icon(imageVector = utilityIcon, contentDescription = name, tint = Color.White, modifier = Modifier.size(size * 0.56f))
        }
    } else if (bitmap != null) {
        Box(
            modifier = Modifier
                .size(size)
                .clip(RoundedCornerShape(size * 0.28f))
                .background(Color.White)
                .border(0.6.dp, Color.Black.copy(alpha = 0.08f), RoundedCornerShape(size * 0.28f))
                .padding(size * 0.14f),
            contentAlignment = Alignment.Center
        ) {
            Image(bitmap = bitmap!!.asImageBitmap(), contentDescription = name, contentScale = ContentScale.Fit)
        }
    } else {
        Box(
            modifier = Modifier
                .size(size)
                .clip(RoundedCornerShape(size * 0.28f))
                .background(Color(accentHex)),
            contentAlignment = Alignment.Center
        ) {
            Text(name.take(1).uppercase(), color = Color.White, fontWeight = FontWeight.Bold, fontSize = (size.value * 0.42f).sp)
        }
    }
}

package com.frax.finance.ui

import android.graphics.BitmapFactory
import android.util.Base64
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Brush
import androidx.compose.material.icons.filled.Wifi
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.frax.finance.model.*
import com.frax.finance.theme.FraxColors

@Composable
fun EmvGoldChip() {
    Box(
        modifier = Modifier
            .width(38.dp)
            .height(27.dp)
            .shadow(3.dp, RoundedCornerShape(6.dp))
            .clip(RoundedCornerShape(6.dp))
            .background(Brush.linearGradient(listOf(Color(0xFFF9E69E), Color(0xFFC9A24D), Color(0xFF8F6A1A))))
            .border(0.8.dp, Color.White.copy(alpha = 0.55f), RoundedCornerShape(6.dp))
    ) {
        Canvas(modifier = Modifier.fillMaxSize()) {
            val pinColor = Color(0xFF5E4211).copy(alpha = 0.55f)
            drawLine(pinColor, Offset(0f, size.height * 0.35f), Offset(size.width, size.height * 0.35f), strokeWidth = 1.5f)
            drawLine(pinColor, Offset(0f, size.height * 0.65f), Offset(size.width, size.height * 0.65f), strokeWidth = 1.5f)
            drawLine(pinColor, Offset(size.width * 0.34f, 0f), Offset(size.width * 0.34f, size.height), strokeWidth = 1.5f)
            drawLine(pinColor, Offset(size.width * 0.66f, 0f), Offset(size.width * 0.66f, size.height), strokeWidth = 1.5f)
        }
    }
}

@Composable
fun CardTemplateCard(
    institution: String,
    label: String,
    last4: String,
    type: AccountType,
    finish: CardFinish,
    balance: Double,
    startHex: Long,
    endHex: Long,
    networkBadge: String = "GPN",
    pattern: CardPattern = CardPattern.WAVES,
    hasEmvChip: Boolean = true,
    customImageBase64: String? = null,
    masked: Boolean = false,
    onCustomize: (() -> Unit)? = null,
    onClick: (() -> Unit)? = null,
    modifier: Modifier = Modifier
) {
    val gradColors = when (finish) {
        CardFinish.OBSIDIAN -> listOf(Color(0xFF101114), Color(0xFF252831))
        CardFinish.GOLD -> listOf(Color(0xFF785515), Color(0xFFD9B25F))
        CardFinish.PEARL -> listOf(Color(0xFF2A2D34), Color(0xFF4B515E))
        CardFinish.BRAND -> listOf(Color(startHex), Color(endHex))
    }

    val customBitmap = remember(customImageBase64) {
        customImageBase64?.let {
            try {
                val bytes = Base64.decode(it, Base64.DEFAULT)
                BitmapFactory.decodeByteArray(bytes, 0, bytes.size)?.asImageBitmap()
            } catch (_: Exception) { null }
        }
    }

    Box(
        modifier = modifier
            .fillMaxWidth()
            .height(186.dp)
            .shadow(14.dp, RoundedCornerShape(22.dp))
            .clip(RoundedCornerShape(22.dp))
            .background(Brush.linearGradient(gradColors))
            .border(1.2.dp, FraxColors.GoldLight.copy(alpha = 0.55f), RoundedCornerShape(22.dp))
            .then(if (onClick != null) Modifier.clickable { onClick() } else Modifier)
    ) {
        if (customBitmap != null) {
            Image(bitmap = customBitmap, contentDescription = null, contentScale = ContentScale.Crop, modifier = Modifier.fillMaxSize())
        } else {
            Canvas(modifier = Modifier.fillMaxSize()) {
                when (pattern) {
                    CardPattern.STRIPES -> {
                        for (i in 0..9) {
                            val x = size.width * 0.42f + i * 32f
                            drawLine(Color.White.copy(alpha = 0.09f), Offset(x, 0f), Offset(x - 130f, size.height), strokeWidth = 3f)
                        }
                    }
                    CardPattern.GUILLOCHE -> {
                        val c = Offset(size.width * 0.85f, size.height * 0.68f)
                        drawCircle(FraxColors.GoldLight.copy(alpha = 0.25f), 200f, c, style = Stroke(2.5f))
                        drawCircle(FraxColors.GoldLight.copy(alpha = 0.16f), 140f, c, style = Stroke(2f))
                        drawCircle(Color.White.copy(alpha = 0.12f), 85f, c, style = Stroke(2f))
                    }
                    else -> {
                        drawCircle(Color.White.copy(alpha = 0.08f), 200f, Offset(size.width * 0.85f, size.height * 0.72f))
                        drawCircle(Color.White.copy(alpha = 0.05f), 140f, Offset(size.width * 0.92f, size.height * 0.22f))
                    }
                }
            }
        }

        // Guaranteed Contrast Gradient Scrim
        Box(
            modifier = Modifier.fillMaxSize().background(
                Brush.verticalGradient(listOf(Color.Black.copy(alpha = 0.34f), Color.Black.copy(alpha = 0.06f), Color.Black.copy(alpha = 0.44f)))
            )
        )

        Column(modifier = Modifier.fillMaxSize().padding(18.dp), verticalArrangement = Arrangement.SpaceBetween) {
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    Box(modifier = Modifier.size(28.dp).clip(CircleShape).background(FraxColors.GoldLight), contentAlignment = Alignment.Center) {
                        Text(institution.take(3).uppercase(), fontSize = 9.sp, fontWeight = FontWeight.Black, color = FraxColors.Obsidian)
                    }
                    Text(institution, fontSize = 16.sp, fontWeight = FontWeight.Bold, fontFamily = com.frax.finance.theme.PlusJakartaSans, color = Color.White, maxLines = 1)
                }
                Text(formatIDR(balance, masked), fontSize = 17.sp, fontWeight = FontWeight.Bold, color = Color.White)
            }

            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    if (hasEmvChip) {
                        EmvGoldChip()
                        Icon(Icons.Default.Wifi, contentDescription = null, tint = Color.White.copy(alpha = 0.8f), modifier = Modifier.size(18.dp).rotate(90f))
                    } else {
                        Text("VAULT CASH", fontSize = 10.sp, fontWeight = FontWeight.Black, letterSpacing = 1.4.sp, color = FraxColors.GoldLight)
                    }
                }
                Text(
                    text = networkBadge,
                    fontSize = 10.sp,
                    fontWeight = FontWeight.Black,
                    color = Color.White,
                    modifier = Modifier.clip(RoundedCornerShape(6.dp)).background(Color.White.copy(alpha = 0.18f)).padding(horizontal = 8.dp, vertical = 3.dp)
                )
            }

            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.Bottom) {
                Column {
                    Text(label, fontSize = 12.sp, fontWeight = FontWeight.SemiBold, color = Color.White.copy(alpha = 0.92f))
                    Text(
                        text = if (last4 == "0000") type.label.uppercase() else "•••• •••• •••• $last4",
                        fontSize = 11.sp,
                        color = Color.White.copy(alpha = 0.78f)
                    )
                }
                if (onCustomize != null) {
                    Row(
                        modifier = Modifier.clip(CircleShape).background(FraxColors.GoldLight).clickable { onCustomize() }.padding(horizontal = 10.dp, vertical = 5.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        Icon(Icons.Default.Brush, contentDescription = "Style", tint = FraxColors.Obsidian, modifier = Modifier.size(13.dp))
                        Text("Style", fontSize = 11.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
                    }
                }
            }
        }
    }
}

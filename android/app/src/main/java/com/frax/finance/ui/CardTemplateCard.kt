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
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.frax.finance.model.AccountType
import com.frax.finance.model.CardFinish
import com.frax.finance.model.formatIDR
import com.frax.finance.theme.FraxColors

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
    customImageBase64: String? = null,
    masked: Boolean = false,
    onCustomize: (() -> Unit)? = null,
    onClick: (() -> Unit)? = null,
    modifier: Modifier = Modifier
) {
    val isPearl = finish == CardFinish.PEARL || (finish == CardFinish.BRAND && institution.equals("Tunai", true))
    val isGold = finish == CardFinish.GOLD
    val isObsidian = finish == CardFinish.OBSIDIAN

    val gradColors = when (finish) {
        CardFinish.OBSIDIAN -> listOf(Color(0xFF121316), Color(0xFF272A33))
        CardFinish.GOLD -> listOf(Color(0xFF9A7222), Color(0xFFE6C775))
        CardFinish.PEARL -> listOf(Color(0xFFF8F7F4), Color(0xFFE4DFD3))
        CardFinish.BRAND -> listOf(Color(startHex), Color(endHex))
    }
    val textColor = if (isPearl || isGold) FraxColors.Obsidian else Color.White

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
            .height(178.dp)
            .shadow(12.dp, RoundedCornerShape(22.dp))
            .clip(RoundedCornerShape(22.dp))
            .background(Brush.linearGradient(gradColors))
            .border(
                width = if (isObsidian) 1.5.dp else 1.dp,
                color = if (isObsidian) FraxColors.Gold.copy(alpha = 0.6f) else Color.White.copy(alpha = 0.25f),
                shape = RoundedCornerShape(22.dp)
            )
            .then(if (onClick != null) Modifier.clickable { onClick() } else Modifier)
    ) {
        if (customBitmap != null) {
            Image(
                bitmap = customBitmap,
                contentDescription = null,
                contentScale = ContentScale.Crop,
                modifier = Modifier.fillMaxSize()
            )
            Box(Modifier.fillMaxSize().background(Color.Black.copy(alpha = 0.24f)))
        } else {
            Canvas(modifier = Modifier.fillMaxSize()) {
                if (institution.equals("BRI", true) && finish == CardFinish.BRAND) {
                    for (i in 0..7) {
                        val xOff = size.width * 0.45f + i * 36f
                        drawLine(Color.White.copy(alpha = 0.08f), Offset(xOff, 0f), Offset(xOff - 120f, size.height), strokeWidth = 4f)
                    }
                } else {
                    drawCircle(color = textColor.copy(alpha = 0.08f), radius = 190f, center = Offset(size.width * 0.85f, size.height * 0.72f))
                    drawCircle(color = textColor.copy(alpha = 0.05f), radius = 130f, center = Offset(size.width * 0.92f, size.height * 0.25f))
                }
            }
        }

        if (type == AccountType.EMONEY && customBitmap == null) {
            Text(
                text = when {
                    institution.contains("e-money", true) -> "e-money"
                    institution.contains("flazz", true) -> "Flazz"
                    institution.contains("brizzi", true) -> "BRIZZI"
                    institution.contains("tapcash", true) -> "TapCash"
                    else -> institution
                },
                fontSize = 28.sp,
                fontWeight = FontWeight.Black,
                color = textColor.copy(alpha = 0.85f),
                modifier = Modifier.align(Alignment.Center)
            )
        }

        Column(
            modifier = Modifier.fillMaxSize().padding(18.dp),
            verticalArrangement = Arrangement.SpaceBetween
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    Box(
                        modifier = Modifier.size(28.dp).clip(CircleShape).background(textColor.copy(alpha = 0.18f)),
                        contentAlignment = Alignment.Center
                    ) {
                        Text(institution.take(3).uppercase(), fontSize = 9.sp, fontWeight = FontWeight.Black, color = textColor)
                    }
                    Text(
                        text = institution,
                        fontSize = 20.sp,
                        fontWeight = FontWeight.Bold,
                        fontStyle = if (institution.equals("BCA", true)) FontStyle.Italic else FontStyle.Normal,
                        color = if (institution.equals("Tunai", true) && finish == CardFinish.BRAND) Color(0xFF0F5B48) else textColor
                    )
                }

                Text(
                    text = formatIDR(balance, masked),
                    fontSize = 17.sp,
                    fontWeight = FontWeight.Bold,
                    color = if (institution.equals("Tunai", true) && finish == CardFinish.BRAND) Color(0xFF1C1917) else textColor
                )
            }

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.Bottom
            ) {
                Column {
                    Text(label, fontSize = 12.sp, color = textColor.copy(alpha = 0.82f))
                    if (last4 != "0000" && type != AccountType.CASH) {
                        Text("•••• $last4", fontSize = 11.sp, fontWeight = FontWeight.SemiBold, color = textColor.copy(alpha = 0.72f))
                    }
                }

                if (onCustomize != null) {
                    IconButton(
                        onClick = onCustomize,
                        modifier = Modifier.size(34.dp).clip(CircleShape).background(Color.Black.copy(alpha = 0.25f))
                    ) {
                        Icon(Icons.Default.Brush, contentDescription = "Style", tint = Color.White, modifier = Modifier.size(16.dp))
                    }
                }
            }
        }
    }
}

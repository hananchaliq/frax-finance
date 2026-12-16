package com.frax.finance.theme

import androidx.compose.material3.Typography
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp
import com.frax.finance.R

/// Frax 60 / 30 / 20 Luxury Palette
object FraxColors {
    val Pearl = Color(0xFFF8F7F4)
    val PureWhite = Color(0xFFFFFFFF)
    val Obsidian = Color(0xFF121316)
    val ObsidianElevated = Color(0xFF1C1E24)
    val Gold = Color(0xFFC9A24D)
    val GoldLight = Color(0xFFE6C775)
    val Emerald = Color(0xFF15803D)
    val Coral = Color(0xFFDC2626)
    val Muted = Color(0xFF52555E)
}

/// Verified Modern Swiss Fintech Font: Outfit (with tabular numerals `tnum`)
val OutfitFont = FontFamily(
    Font(R.font.outfit_regular, FontWeight.Normal),
    Font(R.font.outfit_medium, FontWeight.Medium),
    Font(R.font.outfit_semibold, FontWeight.SemiBold),
    Font(R.font.outfit_bold, FontWeight.Bold),
    Font(R.font.outfit_extrabold, FontWeight.ExtraBold)
)

val FraxTypography = Typography(
    displayLarge = TextStyle(fontFamily = OutfitFont, fontWeight = FontWeight.ExtraBold, fontSize = 32.sp, fontFeatureSettings = "tnum"),
    headlineMedium = TextStyle(fontFamily = OutfitFont, fontWeight = FontWeight.Bold, fontSize = 24.sp, fontFeatureSettings = "tnum"),
    titleLarge = TextStyle(fontFamily = OutfitFont, fontWeight = FontWeight.Bold, fontSize = 19.sp, fontFeatureSettings = "tnum"),
    titleMedium = TextStyle(fontFamily = OutfitFont, fontWeight = FontWeight.SemiBold, fontSize = 16.sp, fontFeatureSettings = "tnum"),
    bodyLarge = TextStyle(fontFamily = OutfitFont, fontWeight = FontWeight.Normal, fontSize = 15.sp, fontFeatureSettings = "tnum"),
    bodyMedium = TextStyle(fontFamily = OutfitFont, fontWeight = FontWeight.Medium, fontSize = 13.sp, fontFeatureSettings = "tnum"),
    labelMedium = TextStyle(fontFamily = OutfitFont, fontWeight = FontWeight.SemiBold, fontSize = 11.sp, fontFeatureSettings = "tnum"),
    labelSmall = TextStyle(fontFamily = OutfitFont, fontWeight = FontWeight.Medium, fontSize = 10.sp, fontFeatureSettings = "tnum")
)

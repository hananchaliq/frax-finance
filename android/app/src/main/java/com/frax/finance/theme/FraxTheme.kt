package com.frax.finance.theme

import androidx.compose.material3.Typography
import androidx.compose.material3.darkColorScheme
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import com.frax.finance.R

/// Frax v5 — Savvr-Inspired Deep OLED Liquid Glass + 24K Champagne Gold Palette
object FraxColors {
    val Canvas = Color(0xFF0A0B0E)
    val GlassSurface = Color(0xFF15171C)
    val GlassElevated = Color(0xFF1E2128)
    val GlassStroke = Color(0x1CFFFFFF)

    // Compatibility aliases
    val Pearl = Color(0xFFF8F7F4)
    val PureWhite = Color(0xFFFFFFFF)
    val Obsidian = Color(0xFF0C0D10)
    val ObsidianElevated = Color(0xFF17191F)

    // Luxury 24K Champagne Gold
    val Gold = Color(0xFFC9A24D)
    val GoldLight = Color(0xFFE8C96D)
    val GoldGlow = Color(0xFFF3DC92)
    val RoseShimmer = Color(0xFFF472B6)

    // Semantic Inks & Status
    val InkPrimary = Color(0xFFF8F7F4)
    val InkSecondary = Color(0xFF9CA3AF)
    val Muted = Color(0xFF8E939E)
    val Emerald = Color(0xFF22C55E)
    val Coral = Color(0xFFEF4444)
    val Amber = Color(0xFFF59E0B)
}

val FraxDarkColorScheme = darkColorScheme(
    primary = FraxColors.GoldLight,
    onPrimary = FraxColors.Obsidian,
    secondary = FraxColors.Gold,
    onSecondary = FraxColors.Obsidian,
    background = FraxColors.Canvas,
    onBackground = FraxColors.InkPrimary,
    surface = FraxColors.GlassSurface,
    onSurface = FraxColors.InkPrimary,
    surfaceVariant = FraxColors.GlassElevated,
    onSurfaceVariant = FraxColors.InkSecondary,
    error = FraxColors.Coral
)

val OutfitFont = FontFamily(
    Font(R.font.outfit_regular, FontWeight.Normal),
    Font(R.font.outfit_medium, FontWeight.Medium),
    Font(R.font.outfit_semibold, FontWeight.SemiBold),
    Font(R.font.outfit_bold, FontWeight.Bold),
    Font(R.font.outfit_extrabold, FontWeight.ExtraBold)
)

private fun tnum(weight: FontWeight = FontWeight.Normal) = TextStyle(
    fontFamily = OutfitFont,
    fontWeight = weight,
    fontFeatureSettings = "tnum"
)

val FraxTypography = Typography(
    displayLarge = tnum(FontWeight.ExtraBold),
    displayMedium = tnum(FontWeight.ExtraBold),
    headlineLarge = tnum(FontWeight.Bold),
    headlineMedium = tnum(FontWeight.Bold),
    titleLarge = tnum(FontWeight.Bold),
    titleMedium = tnum(FontWeight.SemiBold),
    titleSmall = tnum(FontWeight.SemiBold),
    bodyLarge = tnum(FontWeight.Normal),
    bodyMedium = tnum(FontWeight.Medium),
    bodySmall = tnum(FontWeight.Normal),
    labelLarge = tnum(FontWeight.Bold),
    labelMedium = tnum(FontWeight.SemiBold),
    labelSmall = tnum(FontWeight.Medium)
)

package com.frax.finance.theme

import androidx.compose.material3.Typography
import androidx.compose.material3.darkColorScheme
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import com.frax.finance.R

/// Frax v6 — Disciplined Matte OLED + Translucent Liquid Glass Chrome + Restrained 24K Champagne Gold
object FraxColors {
    val Canvas = Color(0xFF090A0D)
    val Surface = Color(0xFF121418)
    val SurfaceElevated = Color(0xFF191C22)
    val Hairline = Color(0x16FFFFFF)
    val HairlineStrong = Color(0x26FFFFFF)

    // Compatibility aliases
    val GlassSurface = Surface
    val GlassElevated = SurfaceElevated
    val Pearl = Color(0xFFF8F7F4)
    val PureWhite = Color(0xFFFFFFFF)
    val Obsidian = Color(0xFF0B0C0F)

    // Single Owned Luxury Accent
    val Gold = Color(0xFFC9A24D)
    val GoldLight = Color(0xFFE2C478)
    val GoldGlow = Color(0xFFEFE0AE)

    // WCAG AAA Inks
    val InkPrimary = Color(0xFFF5F5F7)
    val InkSecondary = Color(0xFF989EA8)
    val Muted = Color(0xFF7B818C)

    // Semantic Status Only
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
    surface = FraxColors.Surface,
    onSurface = FraxColors.InkPrimary,
    surfaceVariant = FraxColors.SurfaceElevated,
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

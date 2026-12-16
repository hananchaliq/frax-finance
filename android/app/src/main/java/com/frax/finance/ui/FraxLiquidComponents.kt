package com.frax.finance.ui

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.spring
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.frax.finance.theme.FraxColors
import dev.chrisbanes.haze.HazeState
import dev.chrisbanes.haze.HazeStyle
import dev.chrisbanes.haze.HazeTint
import dev.chrisbanes.haze.hazeEffect

/// Clean Matte OLED Content Card (ui-unslop: NO muddy gradient fog, NO decorative glow blobs!)
fun Modifier.fraxGlassCard(
    cornerRadius: Dp = 20.dp,
    glowColor: Color? = null
): Modifier {
    val shape = RoundedCornerShape(cornerRadius)
    return this
        .clip(shape)
        .background(FraxColors.Surface)
        .border(width = 0.75.dp, color = FraxColors.Hairline, shape = shape)
}

/// Floating Liquid Glass Circular Action Control (44dp minimum accessible touch target!)
@Composable
fun FraxGlassCircleButton(
    icon: ImageVector,
    size: Dp = 38.dp,
    isAccent: Boolean = false,
    onClick: () -> Unit
) {
    val haptic = LocalHapticFeedback.current
    Box(
        modifier = Modifier
            .sizeIn(minWidth = 42.dp, minHeight = 42.dp)
            .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {
                haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                onClick()
            },
        contentAlignment = Alignment.Center
    ) {
        Box(
            modifier = Modifier
                .size(size)
                .clip(CircleShape)
                .background(
                    if (isAccent) Brush.verticalGradient(listOf(FraxColors.GoldLight, FraxColors.Gold))
                    else Brush.verticalGradient(listOf(Color(0xFF20232B).copy(alpha = 0.85f), Color(0xFF15171D).copy(alpha = 0.92f)))
                )
                .border(
                    width = 0.75.dp,
                    color = if (isAccent) Color.White.copy(alpha = 0.35f) else FraxColors.HairlineStrong,
                    shape = CircleShape
                ),
            contentAlignment = Alignment.Center
        ) {
            Icon(
                imageVector = icon,
                contentDescription = null,
                tint = if (isAccent) FraxColors.Obsidian else FraxColors.InkPrimary,
                modifier = Modifier.size(17.dp)
            )
        }
    }
}

/// Concentric Segmented Control (outer 16dp = inner 12dp + 4dp padding — make-interfaces-feel-better!)
@Composable
fun FraxGlassSegmentedControl(
    items: List<String>,
    selectedIndex: Int,
    onSelect: (Int) -> Unit,
    modifier: Modifier = Modifier
) {
    val haptic = LocalHapticFeedback.current
    Row(
        modifier = modifier
            .fillMaxWidth()
            .fraxGlassCard(cornerRadius = 16.dp)
            .padding(4.dp),
        horizontalArrangement = Arrangement.spacedBy(4.dp)
    ) {
        items.forEachIndexed { idx, title ->
            val active = selectedIndex == idx
            Box(
                modifier = Modifier
                    .weight(1f)
                    .heightIn(min = 38.dp)
                    .clip(RoundedCornerShape(12.dp))
                    .background(if (active) FraxColors.GoldLight else Color.Transparent)
                    .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {
                        haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                        onSelect(idx)
                    },
                contentAlignment = Alignment.Center
            ) {
                Text(
                    text = title,
                    fontSize = 13.sp,
                    fontWeight = if (active) FontWeight.Bold else FontWeight.Medium,
                    color = if (active) FraxColors.Obsidian else FraxColors.InkSecondary,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
            }
        }
    }
}

/// Signature iOS-style Liquid Glass Droplet Toggle
@Composable
fun FraxLiquidToggle(
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit,
    modifier: Modifier = Modifier
) {
    val haptic = LocalHapticFeedback.current
    var isPressed by remember { mutableStateOf(false) }

    val trackColor by animateColorAsState(
        targetValue = if (checked) FraxColors.GoldLight else Color.White.copy(alpha = 0.16f),
        animationSpec = spring(stiffness = Spring.StiffnessMedium),
        label = "track"
    )
    val thumbWidth by animateDpAsState(
        targetValue = if (isPressed) 34.dp else 26.dp,
        animationSpec = spring(dampingRatio = Spring.DampingRatioMediumBouncy, stiffness = Spring.StiffnessMedium),
        label = "w"
    )
    val thumbOffset by animateDpAsState(
        targetValue = if (checked) (if (isPressed) 19.dp else 27.dp) else 3.dp,
        animationSpec = spring(dampingRatio = 0.65f, stiffness = Spring.StiffnessMediumLow),
        label = "x"
    )

    Box(
        modifier = modifier
            .width(56.dp)
            .height(32.dp)
            .clip(CircleShape)
            .background(trackColor)
            .border(0.8.dp, if (checked) FraxColors.GoldGlow else Color.White.copy(alpha = 0.2f), CircleShape)
            .pointerInput(checked) {
                detectTapGestures(
                    onPress = { isPressed = true; tryAwaitRelease(); isPressed = false },
                    onTap = { haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove); onCheckedChange(!checked) }
                )
            },
        contentAlignment = Alignment.CenterStart
    ) {
        Box(
            modifier = Modifier
                .offset(x = thumbOffset)
                .width(thumbWidth)
                .height(26.dp)
                .shadow(if (isPressed) 6.dp else 2.dp, CircleShape)
                .clip(CircleShape)
                .background(if (isPressed) Color.White.copy(alpha = 0.78f) else Color.White)
        )
    }
}

/// Floating Liquid Glass Bottom Dock — Powered by REAL GPU Haze Backdrop Blur (1:1 Twin of Native iOS 26 GlassEffectContainer!)
@Composable
fun FraxSavvrBottomDock(
    selectedTab: Int,
    lainnyaOpen: Boolean,
    onSelectTab: (Int) -> Unit,
    onOpenLainnya: () -> Unit,
    onOpenAddTx: () -> Unit,
    hazeState: HazeState? = null,
    modifier: Modifier = Modifier
) {
    val haptic = LocalHapticFeedback.current
    val dockShape = RoundedCornerShape(28.dp)
    val glassBgModifier = if (hazeState != null) {
        Modifier
            .clip(dockShape)
            .hazeEffect(
                state = hazeState,
                style = HazeStyle(
                    backgroundColor = Color(0xFF14161C),
                    blurRadius = 22.dp,
                    tint = HazeTint(Color(0xFF14161C).copy(alpha = 0.72f)),
                    noiseFactor = 0.08f
                )
            )
    } else {
        Modifier
            .clip(dockShape)
            .background(Brush.verticalGradient(listOf(Color(0xFF1D2028).copy(alpha = 0.90f), Color(0xFF121419).copy(alpha = 0.96f))))
    }

    Box(
        modifier = modifier.fillMaxWidth(),
        contentAlignment = Alignment.TopCenter
    ) {
        Row(
            modifier = Modifier
                .padding(top = 14.dp)
                .fillMaxWidth()
                .shadow(18.dp, dockShape)
                .then(glassBgModifier)
                .border(0.85.dp, FraxColors.HairlineStrong, dockShape)
                .padding(horizontal = 8.dp, vertical = 9.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            DockTabItem("Beranda", Icons.Default.Home, selectedTab == 0 && !lainnyaOpen, Modifier.weight(1f)) {
                haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove); onSelectTab(0)
            }
            DockTabItem("Dompet", Icons.Default.CreditCard, selectedTab == 1 && !lainnyaOpen, Modifier.weight(1f)) {
                haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove); onSelectTab(1)
            }
            Spacer(Modifier.width(72.dp))
            DockTabItem("Transaksi", Icons.Default.SwapHoriz, selectedTab == 2 && !lainnyaOpen, Modifier.weight(1f)) {
                haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove); onSelectTab(2)
            }
            DockTabItem("Lainnya", Icons.Default.GridView, lainnyaOpen, Modifier.weight(1f)) {
                haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove); onOpenLainnya()
            }
        }

        // Crisp 24K Gold Liquid Glass Center '+' FAB (ZERO muddy halo!)
        Box(
            modifier = Modifier
                .size(56.dp)
                .shadow(12.dp, CircleShape)
                .clip(CircleShape)
                .background(Brush.verticalGradient(listOf(FraxColors.GoldGlow, FraxColors.GoldLight)))
                .border(0.9.dp, Color.White.copy(alpha = 0.4f), CircleShape)
                .clickable {
                    haptic.performHapticFeedback(HapticFeedbackType.LongPress)
                    onOpenAddTx()
                },
            contentAlignment = Alignment.Center
        ) {
            Icon(Icons.Default.Add, contentDescription = "Tambah Transaksi", tint = FraxColors.Obsidian, modifier = Modifier.size(26.dp))
        }
    }
}

@Composable
private fun DockTabItem(label: String, icon: ImageVector, active: Boolean, modifier: Modifier = Modifier, onClick: () -> Unit) {
    val bgColor by animateColorAsState(
        targetValue = if (active) FraxColors.GoldLight.copy(alpha = 0.12f) else Color.Transparent,
        animationSpec = spring(stiffness = Spring.StiffnessMedium),
        label = "dockBg"
    )
    Column(
        modifier = modifier
            .heightIn(min = 44.dp)
            .clip(CircleShape)
            .background(bgColor)
            .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) { onClick() },
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.Center
    ) {
        Icon(icon, contentDescription = label, tint = if (active) FraxColors.GoldLight else Color.White.copy(alpha = 0.56f), modifier = Modifier.size(20.dp))
        Spacer(Modifier.height(2.dp))
        Text(label, fontSize = 10.sp, fontWeight = if (active) FontWeight.Bold else FontWeight.Medium, color = if (active) FraxColors.GoldLight else Color.White.copy(alpha = 0.56f), maxLines = 1)
    }
}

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

/// Multi-layer Refractive Dark Liquid Glass Surface (1:1 Twin of iOS 26 FraxLiquidGlass)
fun Modifier.fraxGlassCard(
    cornerRadius: Dp = 22.dp,
    glowColor: Color? = null
): Modifier {
    val shape = RoundedCornerShape(cornerRadius)
    return this
        .shadow(14.dp, shape, ambientColor = Color.Black.copy(alpha = 0.45f), spotColor = (glowColor ?: Color.Black).copy(alpha = 0.25f))
        .clip(shape)
        .background(
            Brush.linearGradient(
                listOf(
                    Color(0xFF20232B).copy(alpha = 0.88f),
                    Color(0xFF13151A).copy(alpha = 0.94f)
                )
            )
        )
        .then(
            if (glowColor != null) {
                Modifier.background(
                    Brush.radialGradient(
                        listOf(glowColor.copy(alpha = 0.20f), Color.Transparent)
                    )
                )
            } else Modifier
        )
        .border(
            width = 0.9.dp,
            brush = Brush.linearGradient(
                listOf(
                    Color.White.copy(alpha = 0.22f),
                    (glowColor ?: FraxColors.GoldLight).copy(alpha = 0.16f),
                    Color.White.copy(alpha = 0.05f)
                )
            ),
            shape = shape
        )
}

/// Exact Savvr Circular Liquid Glass Icon Button (Top bar 5 actions & header '+')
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
            .size(size)
            .shadow(if (isAccent) 12.dp else 4.dp, CircleShape, spotColor = if (isAccent) FraxColors.GoldLight else Color.Black)
            .clip(CircleShape)
            .background(
                if (isAccent) Brush.linearGradient(listOf(FraxColors.GoldGlow, FraxColors.GoldLight, FraxColors.Gold))
                else Brush.verticalGradient(listOf(Color(0xFF21242C), Color(0xFF17191F)))
            )
            .border(
                width = 0.85.dp,
                color = if (isAccent) Color.White.copy(alpha = 0.45f) else Color.White.copy(alpha = 0.14f),
                shape = CircleShape
            )
            .clickable {
                haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                onClick()
            },
        contentAlignment = Alignment.Center
    ) {
        Icon(
            imageVector = icon,
            contentDescription = null,
            tint = if (isAccent) FraxColors.Obsidian else Color.White.copy(alpha = 0.88f),
            modifier = Modifier.size(size * 0.48f)
        )
    }
}

/// Exact Savvr Segmented Liquid Glass Control (Dompet | Kartu Kredit | Kategori)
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
            .fraxGlassCard(cornerRadius = 18.dp)
            .padding(4.dp),
        horizontalArrangement = Arrangement.spacedBy(4.dp)
    ) {
        items.forEachIndexed { idx, title ->
            val active = selectedIndex == idx
            Box(
                modifier = Modifier
                    .weight(1f)
                    .clip(RoundedCornerShape(14.dp))
                    .background(
                        if (active) Brush.verticalGradient(listOf(FraxColors.GoldGlow, FraxColors.GoldLight))
                        else Brush.verticalGradient(listOf(Color.Transparent, Color.Transparent))
                    )
                    .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {
                        haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                        onSelect(idx)
                    }
                    .padding(vertical = 11.dp),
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

/// Signature iOS-style Liquid Glass On/Off Switch (Dark OLED calibrated)
@Composable
fun FraxLiquidToggle(
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit,
    modifier: Modifier = Modifier
) {
    val haptic = LocalHapticFeedback.current
    var isPressed by remember { mutableStateOf(false) }

    val trackColor by animateColorAsState(
        targetValue = if (checked) FraxColors.Gold else Color.White.copy(alpha = 0.16f),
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
            .background(
                if (checked) Brush.horizontalGradient(listOf(FraxColors.Gold, FraxColors.GoldLight))
                else Brush.horizontalGradient(listOf(trackColor, trackColor))
            )
            .border(1.dp, if (checked) FraxColors.GoldGlow else Color.White.copy(alpha = 0.22f), CircleShape)
            .pointerInput(checked) {
                detectTapGestures(
                    onPress = {
                        isPressed = true
                        tryAwaitRelease()
                        isPressed = false
                    },
                    onTap = {
                        haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                        onCheckedChange(!checked)
                    }
                )
            },
        contentAlignment = Alignment.CenterStart
    ) {
        Box(
            modifier = Modifier
                .offset(x = thumbOffset)
                .width(thumbWidth)
                .height(26.dp)
                .shadow(if (isPressed) 8.dp else 3.dp, CircleShape)
                .clip(CircleShape)
                .background(if (isPressed) Color.White.copy(alpha = 0.72f) else Color.White)
                .border(1.dp, Color.White.copy(alpha = 0.9f), CircleShape)
        )
    }
}

/// Exact Savvr Floating Liquid Glass Bottom Dock with CENTER Protruding Glowing '+' Circle!
@Composable
fun FraxSavvrBottomDock(
    selectedTab: Int,
    lainnyaOpen: Boolean,
    onSelectTab: (Int) -> Unit,
    onOpenLainnya: () -> Unit,
    onOpenAddTx: () -> Unit,
    modifier: Modifier = Modifier
) {
    val haptic = LocalHapticFeedback.current
    Box(
        modifier = modifier.fillMaxWidth(),
        contentAlignment = Alignment.TopCenter
    ) {
        // Floating Liquid Glass Capsule Bar
        Row(
            modifier = Modifier
                .padding(top = 14.dp)
                .fillMaxWidth()
                .shadow(20.dp, RoundedCornerShape(30.dp))
                .clip(RoundedCornerShape(30.dp))
                .background(Brush.verticalGradient(listOf(Color(0xFF1F222A).copy(alpha = 0.94f), Color(0xFF13151A).copy(alpha = 0.97f))))
                .border(
                    width = 0.95.dp,
                    brush = Brush.linearGradient(listOf(Color.White.copy(alpha = 0.24f), FraxColors.GoldLight.copy(alpha = 0.22f), Color.White.copy(alpha = 0.06f))),
                    shape = RoundedCornerShape(30.dp)
                )
                .padding(horizontal = 8.dp, vertical = 10.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            DockTabItem("Beranda", Icons.Default.Home, selectedTab == 0 && !lainnyaOpen, Modifier.weight(1f)) {
                haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                onSelectTab(0)
            }
            DockTabItem("Dompet", Icons.Default.CreditCard, selectedTab == 1 && !lainnyaOpen, Modifier.weight(1f)) {
                haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                onSelectTab(1)
            }

            // Space for center protruding glowing '+' circle
            Spacer(Modifier.width(72.dp))

            DockTabItem("Transaksi", Icons.Default.SwapHoriz, selectedTab == 2 && !lainnyaOpen, Modifier.weight(1f)) {
                haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                onSelectTab(2)
            }
            DockTabItem("Lainnya", Icons.Default.GridView, lainnyaOpen, Modifier.weight(1f)) {
                haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                onOpenLainnya()
            }
        }

        // CENTER Protruding Glowing 24K Gold '+' Circle (Exact Savvr silhouette!)
        Box(
            modifier = Modifier
                .size(58.dp)
                .shadow(18.dp, CircleShape, ambientColor = FraxColors.GoldLight, spotColor = FraxColors.GoldLight)
                .clip(CircleShape)
                .background(Brush.linearGradient(listOf(FraxColors.GoldGlow, FraxColors.GoldLight, FraxColors.Gold)))
                .border(1.1.dp, Color.White.copy(alpha = 0.55f), CircleShape)
                .clickable {
                    haptic.performHapticFeedback(HapticFeedbackType.LongPress)
                    onOpenAddTx()
                },
            contentAlignment = Alignment.Center
        ) {
            Icon(Icons.Default.Add, contentDescription = "Tambah Transaksi", tint = FraxColors.Obsidian, modifier = Modifier.size(28.dp))
        }
    }
}

@Composable
private fun DockTabItem(
    label: String,
    icon: ImageVector,
    active: Boolean,
    modifier: Modifier = Modifier,
    onClick: () -> Unit
) {
    Column(
        modifier = modifier
            .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) { onClick() }
            .padding(vertical = 2.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(3.dp)
    ) {
        Icon(
            imageVector = icon,
            contentDescription = label,
            tint = if (active) FraxColors.GoldLight else Color.White.copy(alpha = 0.56f),
            modifier = Modifier.size(21.dp)
        )
        Text(
            text = label,
            fontSize = 10.sp,
            fontWeight = if (active) FontWeight.Bold else FontWeight.Medium,
            color = if (active) FraxColors.GoldLight else Color.White.copy(alpha = 0.56f),
            maxLines = 1
        )
    }
}

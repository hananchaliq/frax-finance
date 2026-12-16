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
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.frax.finance.theme.FraxColors

/// Signature iOS-style Liquid Glass On/Off Switch on Android:
/// Morphs into an elongated translucent glass droplet with spring physics on press/toggle.
@Composable
fun FraxLiquidToggle(
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit,
    modifier: Modifier = Modifier
) {
    val haptic = LocalHapticFeedback.current
    var isPressed by remember { mutableStateOf(false) }

    val trackColor by animateColorAsState(
        targetValue = if (checked) FraxColors.Gold else Color.Black.copy(alpha = 0.14f),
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
            .border(1.dp, if (checked) FraxColors.GoldLight else Color.Black.copy(alpha = 0.12f), CircleShape)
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

/// iOS-identical Floating Frosted Liquid Glass Navigation Pill
@Composable
fun FraxLiquidNavBar(
    selectedTab: Int,
    items: List<Pair<String, ImageVector>>,
    onSelect: (Int) -> Unit,
    modifier: Modifier = Modifier
) {
    val haptic = LocalHapticFeedback.current
    Row(
        modifier = modifier
            .shadow(18.dp, RoundedCornerShape(30.dp))
            .clip(RoundedCornerShape(30.dp))
            .background(Brush.verticalGradient(listOf(Color(0xFF1C1E24).copy(alpha = 0.94f), FraxColors.Obsidian.copy(alpha = 0.98f))))
            .border(1.dp, FraxColors.GoldLight.copy(alpha = 0.42f), RoundedCornerShape(30.dp))
            .padding(6.dp),
        horizontalArrangement = Arrangement.spacedBy(4.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        items.forEachIndexed { index, (label, icon) ->
            val active = selectedTab == index
            Box(
                modifier = Modifier
                    .weight(1f)
                    .height(46.dp)
                    .clip(RoundedCornerShape(24.dp))
                    .background(
                        if (active) Brush.verticalGradient(listOf(FraxColors.GoldLight, FraxColors.Gold))
                        else Brush.verticalGradient(listOf(Color.Transparent, Color.Transparent))
                    )
                    .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {
                        haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                        onSelect(index)
                    },
                contentAlignment = Alignment.Center
            ) {
                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    Icon(
                        imageVector = icon,
                        contentDescription = label,
                        tint = if (active) FraxColors.Obsidian else Color.White.copy(alpha = 0.76f),
                        modifier = Modifier.size(18.dp)
                    )
                    Text(
                        text = label,
                        fontSize = 10.sp,
                        fontWeight = if (active) FontWeight.Bold else FontWeight.Medium,
                        color = if (active) FraxColors.Obsidian else Color.White.copy(alpha = 0.76f)
                    )
                }
            }
        }
    }
}

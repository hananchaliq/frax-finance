package com.frax.finance.ui

import androidx.compose.animation.*
import androidx.compose.animation.core.*
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectHorizontalDragGestures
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
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.PathMeasure
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.TextUnit
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.frax.finance.theme.FraxColors
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlin.math.cos
import kotlin.math.roundToInt
import kotlin.math.sin

// MARK: - 1. Precision Per-Digit Rolling Odometer Text (1:1 Twin of SwiftUI .numericText)
@Composable
fun FraxRollingNumberText(
    text: String,
    fontSize: TextUnit,
    fontWeight: FontWeight = FontWeight.ExtraBold,
    color: Color = FraxColors.InkPrimary,
    modifier: Modifier = Modifier
) {
    Row(modifier = modifier, verticalAlignment = Alignment.CenterVertically) {
        text.forEachIndexed { idx, ch ->
            AnimatedContent(
                targetState = ch,
                transitionSpec = {
                    (slideInVertically(animationSpec = spring(dampingRatio = 0.8f, stiffness = 460f)) { -it / 2 } + fadeIn())
                        .togetherWith(slideOutVertically(animationSpec = spring(dampingRatio = 0.8f, stiffness = 460f)) { it / 2 } + fadeOut())
                        .using(SizeTransform(clip = false))
                },
                label = "digit_$idx"
            ) { targetChar ->
                Text(
                    text = targetChar.toString(),
                    fontSize = fontSize,
                    fontWeight = fontWeight,
                    color = color,
                    maxLines = 1,
                    softWrap = false
                )
            }
        }
    }
}

// MARK: - 2. Precision 44-Tick Segmented Radial Gauge + Optional Live "HARI INI" Needle
@Composable
fun FraxTickRadialGauge(
    progress: Float,
    centerTitle: String,
    centerSubtitle: String,
    modifier: Modifier = Modifier,
    tickCount: Int = 44,
    accentColor: Color = FraxColors.GoldLight,
    todayMarkerRatio: Float? = null,
    topBadge: String? = null,
    diameter: Dp = 216.dp
) {
    val animProgress by animateFloatAsState(
        targetValue = progress.coerceIn(0f, 1f),
        animationSpec = spring(dampingRatio = 0.82f, stiffness = 210f),
        label = "gaugeProgress"
    )

    Box(modifier = modifier.size(diameter), contentAlignment = Alignment.Center) {
        Canvas(modifier = Modifier.fillMaxSize()) {
            val cx = size.width / 2f
            val cy = size.height / 2f
            val radius = (minOf(size.width, size.height) / 2f) - 14.dp.toPx()
            val startDeg = 150.0
            val sweepDeg = 240.0
            val activeTicks = (tickCount * animProgress).roundToInt()

            for (i in 0 until tickCount) {
                val frac = i.toDouble() / (tickCount - 1).coerceAtLeast(1).toDouble()
                val rad = Math.toRadians(startDeg + frac * sweepDeg)
                val isMajor = i % 5 == 0
                val tickLen = if (isMajor) 15.dp.toPx() else 9.5.dp.toPx()
                val innerR = radius - tickLen
                val p1 = Offset(cx + (cos(rad) * innerR).toFloat(), cy + (sin(rad) * innerR).toFloat())
                val p2 = Offset(cx + (cos(rad) * radius).toFloat(), cy + (sin(rad) * radius).toFloat())
                val isFilled = i < activeTicks
                val color = if (isFilled) accentColor else Color.White.copy(alpha = if (isMajor) 0.16f else 0.11f)
                drawLine(
                    color = color,
                    start = p1,
                    end = p2,
                    strokeWidth = if (isFilled) (if (isMajor) 3.0.dp.toPx() else 2.1.dp.toPx()) else (if (isMajor) 2.6.dp.toPx() else 1.8.dp.toPx()),
                    cap = StrokeCap.Round
                )
            }

            if (todayMarkerRatio != null) {
                val clamped = todayMarkerRatio.coerceIn(0f, 1f)
                val rad = Math.toRadians(startDeg + clamped * sweepDeg)
                val innerR = radius - 20.dp.toPx()
                val outerR = radius + 6.dp.toPx()
                drawLine(
                    color = Color.White,
                    start = Offset(cx + (cos(rad) * innerR).toFloat(), cy + (sin(rad) * innerR).toFloat()),
                    end = Offset(cx + (cos(rad) * outerR).toFloat(), cy + (sin(rad) * outerR).toFloat()),
                    strokeWidth = 2.4.dp.toPx(),
                    cap = StrokeCap.Round
                )
            }
        }

        Column(
            modifier = Modifier.width(diameter * 0.72f).offset(y = 6.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(3.dp)
        ) {
            if (topBadge != null) {
                Text(topBadge, fontSize = 11.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.InkSecondary)
            }
            Text(
                centerTitle,
                fontSize = if (diameter > 160.dp) 26.sp else 24.sp,
                fontWeight = FontWeight.ExtraBold,
                color = FraxColors.InkPrimary,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
            Text(
                centerSubtitle,
                fontSize = 11.sp,
                fontWeight = FontWeight.Medium,
                color = accentColor,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
        }
    }
}

// MARK: - 3. Dual-Line Cumulative Month-Comparison Curve (Animated Draw + Live Endpoint Dot)
@Composable
fun FraxCumulativeCurveChart(
    currentSeries: List<Double>,
    previousSeries: List<Double>,
    modifier: Modifier = Modifier,
    accentColor: Color = FraxColors.GoldLight
) {
    var started by remember { mutableStateOf(false) }
    LaunchedEffect(Unit) { started = true }

    val drawProgress by animateFloatAsState(
        targetValue = if (started) 1f else 0f,
        animationSpec = tween(durationMillis = 760, easing = FastOutSlowInEasing),
        label = "curveDraw"
    )
    val infiniteTransition = rememberInfiniteTransition(label = "dotPulse")
    val pulseRadius by infiniteTransition.animateFloat(
        initialValue = 7f,
        targetValue = 12f,
        animationSpec = infiniteRepeatable(tween(1300), RepeatMode.Reverse),
        label = "dotR"
    )

    Canvas(modifier = modifier.fillMaxWidth()) {
        val w = size.width
        val h = size.height
        val maxVal = ((currentSeries + previousSeries).maxOrNull() ?: 1.0).coerceAtLeast(1.0)
        val dash = PathEffect.dashPathEffect(floatArrayOf(10f, 10f))

        drawLine(Color.White.copy(alpha = 0.06f), Offset(0f, h - 4f), Offset(w, h - 4f), strokeWidth = 1.5f, pathEffect = dash)
        drawLine(Color.White.copy(alpha = 0.06f), Offset(0f, h * 0.5f), Offset(w, h * 0.5f), strokeWidth = 1.5f, pathEffect = dash)

        fun buildPoints(vals: List<Double>): List<Offset> {
            if (vals.size < 2) return emptyList()
            val usableH = (h - 24f).coerceAtLeast(12f)
            return vals.mapIndexed { idx, v ->
                val x = w * (idx.toFloat() / (vals.size - 1).toFloat())
                val y = (h - 10f) - usableH * (v / maxVal).toFloat()
                Offset(x, y)
            }
        }

        fun buildSmoothPath(pts: List<Offset>): Path {
            val p = Path()
            if (pts.isEmpty()) return p
            p.moveTo(pts.first().x, pts.first().y)
            for (i in 1 until pts.size) {
                val prev = pts[i - 1]
                val curr = pts[i]
                val mid = Offset((prev.x + curr.x) / 2f, (prev.y + curr.y) / 2f)
                p.quadraticTo(prev.x, prev.y, mid.x, mid.y)
                if (i == pts.lastIndex) p.lineTo(curr.x, curr.y)
            }
            return p
        }

        val prevPts = buildPoints(previousSeries)
        val curPts = buildPoints(currentSeries)

        if (prevPts.size >= 2) {
            drawPath(
                buildSmoothPath(prevPts),
                color = Color.White.copy(alpha = 0.24f),
                style = Stroke(width = 1.5.dp.toPx(), cap = StrokeCap.Round, join = StrokeJoin.Round)
            )
        }

        if (curPts.size >= 2) {
            val fullPath = buildSmoothPath(curPts)
            val measure = PathMeasure().apply { setPath(fullPath, false) }
            val trimmed = Path()
            measure.getSegment(0f, measure.length * drawProgress, trimmed, true)
            drawPath(
                trimmed,
                color = FraxColors.InkPrimary,
                style = Stroke(width = 2.5.dp.toPx(), cap = StrokeCap.Round, join = StrokeJoin.Round)
            )
            if (drawProgress > 0.9f) {
                val last = curPts.last()
                drawCircle(accentColor.copy(alpha = 0.22f), radius = pulseRadius.dp.toPx(), center = last)
                drawCircle(accentColor, radius = 4.2.dp.toPx(), center = last)
                drawCircle(FraxColors.Obsidian, radius = 1.6.dp.toPx(), center = last)
            }
        }
    }
}

// MARK: - 4. Finnit-Style Kinetic "Geser untuk simpan" Draggable Pill
@Composable
fun FraxSlideToSaveButton(
    title: String,
    accentColor: Color,
    enabled: Boolean = true,
    onConfirm: () -> Unit,
    modifier: Modifier = Modifier
) {
    val haptic = LocalHapticFeedback.current
    val density = LocalDensity.current
    val scope = rememberCoroutineScope()

    var trackWidthPx by remember { mutableFloatStateOf(0f) }
    val thumbSizeDp = 46.dp
    val thumbSizePx = with(density) { thumbSizeDp.toPx() }
    val insetPx = with(density) { 5.dp.toPx() }
    val maxDrag = (trackWidthPx - thumbSizePx - insetPx * 2).coerceAtLeast(1f)

    val dragX = remember { Animatable(0f) }
    var completed by remember { mutableStateOf(false) }

    val progress = (dragX.value / maxDrag).coerceIn(0f, 1f)

    Box(
        modifier = modifier
            .fillMaxWidth()
            .height(56.dp)
            .alpha(if (enabled) 1f else 0.48f)
            .onSizeChanged { trackWidthPx = it.width.toFloat() }
            .clip(CircleShape)
            .background(FraxColors.SurfaceElevated)
            .border(0.75.dp, FraxColors.HairlineStrong, CircleShape)
            .clickable(enabled = enabled && !completed) {
                scope.launch {
                    haptic.performHapticFeedback(HapticFeedbackType.LongPress)
                    completed = true
                    dragX.animateTo(maxDrag, spring(dampingRatio = 0.78f, stiffness = 420f))
                    delay(140)
                    onConfirm()
                }
            },
        contentAlignment = Alignment.CenterStart
    ) {
        // Progressive accent sweep behind thumb
        val sweepWidthDp = with(density) { (thumbSizePx + insetPx * 2 + dragX.value).toDp() }
        Box(
            modifier = Modifier
                .width(sweepWidthDp)
                .fillMaxHeight()
                .clip(CircleShape)
                .background(accentColor.copy(alpha = 0.18f + 0.35f * progress))
        )

        // Guidance label
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .alpha(if (completed) 1f else (1f - progress * 1.4f).coerceIn(0.15f, 1f)),
            horizontalArrangement = Arrangement.Center,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                if (completed) "Tersimpan" else title,
                fontSize = 15.sp,
                fontWeight = FontWeight.Bold,
                color = if (completed) accentColor else FraxColors.InkPrimary
            )
            if (!completed) {
                Spacer(Modifier.width(4.dp))
                Icon(Icons.Default.KeyboardDoubleArrowRight, contentDescription = null, tint = FraxColors.InkSecondary, modifier = Modifier.size(16.dp))
            }
        }

        // Draggable Circular Arrow Thumb
        Box(
            modifier = Modifier
                .offset { IntOffset((insetPx + dragX.value).roundToInt(), 0) }
                .size(thumbSizeDp)
                .clip(CircleShape)
                .background(accentColor)
                .pointerInput(enabled, completed, maxDrag) {
                    detectHorizontalDragGestures(
                        onHorizontalDrag = { _, dragAmount ->
                            if (!enabled || completed) return@detectHorizontalDragGestures
                            scope.launch {
                                dragX.snapTo((dragX.value + dragAmount).coerceIn(0f, maxDrag))
                            }
                        },
                        onDragEnd = {
                            if (!enabled || completed) return@detectHorizontalDragGestures
                            scope.launch {
                                if (dragX.value / maxDrag >= 0.76f) {
                                    completed = true
                                    haptic.performHapticFeedback(HapticFeedbackType.LongPress)
                                    dragX.animateTo(maxDrag, spring(dampingRatio = 0.78f, stiffness = 420f))
                                    delay(140)
                                    onConfirm()
                                } else {
                                    haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                                    dragX.animateTo(0f, spring(dampingRatio = 0.68f, stiffness = 360f))
                                }
                            }
                        }
                    )
                },
            contentAlignment = Alignment.Center
        ) {
            Icon(
                if (completed) Icons.Default.Check else Icons.Default.ArrowForward,
                contentDescription = null,
                tint = if (accentColor == FraxColors.Coral) Color.White else FraxColors.Obsidian,
                modifier = Modifier.size(20.dp)
            )
        }
    }
}

// MARK: - 5. Finnit-Style Compact Calculator Keypad (+ − × ÷ + 0-9 + 000 + Backspace)
@Composable
fun FraxCalculatorKeypad(
    rawExpression: String,
    onExpressionChange: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    val haptic = LocalHapticFeedback.current
    val ops = listOf("+", "−", "×", "÷")
    val rows = listOf(
        listOf("1", "2", "3"),
        listOf("4", "5", "6"),
        listOf("7", "8", "9"),
        listOf("000", "0", "⌫")
    )

    Column(modifier = modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            ops.forEach { op ->
                Box(
                    modifier = Modifier
                        .weight(1f)
                        .height(36.dp)
                        .clip(RoundedCornerShape(11.dp))
                        .background(FraxColors.SurfaceElevated)
                        .clickable {
                            haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                            if (rawExpression.isNotEmpty()) {
                                val trimmed = if (ops.contains(rawExpression.last().toString())) rawExpression.dropLast(1) else rawExpression
                                onExpressionChange(trimmed + op)
                            }
                        },
                    contentAlignment = Alignment.Center
                ) {
                    Text(op, fontSize = 17.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkSecondary)
                }
            }
        }

        rows.forEach { row ->
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                row.forEach { key ->
                    Box(
                        modifier = Modifier
                            .weight(1f)
                            .height(46.dp)
                            .clip(RoundedCornerShape(13.dp))
                            .background(FraxColors.Surface)
                            .border(0.75.dp, FraxColors.Hairline, RoundedCornerShape(13.dp))
                            .clickable {
                                haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                                when {
                                    key == "⌫" -> if (rawExpression.isNotEmpty()) onExpressionChange(rawExpression.dropLast(1))
                                    rawExpression == "0" && key != "000" -> onExpressionChange(key)
                                    rawExpression.length < 16 -> onExpressionChange(rawExpression + key)
                                }
                            },
                        contentAlignment = Alignment.Center
                    ) {
                        if (key == "⌫") {
                            Icon(Icons.Default.Backspace, contentDescription = "Hapus", tint = FraxColors.InkSecondary, modifier = Modifier.size(18.dp))
                        } else {
                            Text(key, fontSize = 19.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                        }
                    }
                }
            }
        }
    }
}

fun evaluateKeypadExpression(expr: String): Double {
    val clean = expr.replace("×", "*").replace("÷", "/").replace("−", "-").trim('+', '-', '*', '/', ' ')
    if (clean.isEmpty()) return 0.0
    clean.toDoubleOrNull()?.let { return it.coerceAtLeast(0.0) }
    val numbers = mutableListOf<Double>()
    val operators = mutableListOf<Char>()
    val cur = StringBuilder()
    for (ch in clean) {
        if (ch.isDigit() || ch == '.') {
            cur.append(ch)
        } else if (ch in "+-*/" && cur.isNotEmpty()) {
            cur.toString().toDoubleOrNull()?.let { numbers.add(it); operators.add(ch) }
            cur.clear()
        }
    }
    if (cur.isNotEmpty()) cur.toString().toDoubleOrNull()?.let { numbers.add(it) }
    var acc = numbers.firstOrNull() ?: return 0.0
    operators.forEachIndexed { idx, op ->
        if (idx + 1 < numbers.size) {
            val rhs = numbers[idx + 1]
            when (op) {
                '+' -> acc += rhs
                '-' -> acc -= rhs
                '*' -> acc *= rhs
                '/' -> if (rhs != 0.0) acc /= rhs
            }
        }
    }
    return acc.coerceAtLeast(0.0)
}

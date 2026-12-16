package com.frax.finance.ui

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.frax.finance.R
import com.frax.finance.theme.FraxColors
import com.frax.finance.theme.OutfitFont
import com.frax.finance.viewmodel.FraxViewModel

@Composable
fun AuthScreen(vm: FraxViewModel) {
    var isRegister by remember { mutableStateOf(true) }
    var name by remember { mutableStateOf("") }
    var email by remember { mutableStateOf("") }
    var password by remember { mutableStateOf("") }
    var errorMsg by remember { mutableStateOf<String?>(null) }

    var showRestore by remember { mutableStateOf(false) }
    var restoreToken by remember { mutableStateOf("") }
    var restorePass by remember { mutableStateOf("") }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(FraxColors.Canvas)
            .verticalScroll(rememberScrollState())
            .padding(24.dp),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        Spacer(Modifier.height(34.dp))

        // Real Sculpted Liquid Glass Frax AppIcon
        Image(
            painter = painterResource(id = R.drawable.frax_brand_icon),
            contentDescription = "Frax Icon",
            contentScale = ContentScale.Crop,
            modifier = Modifier
                .size(92.dp)
                .shadow(20.dp, RoundedCornerShape(24.dp), spotColor = FraxColors.GoldLight)
                .clip(RoundedCornerShape(24.dp))
                .border(1.2.dp, Brush.linearGradient(listOf(Color.White.copy(alpha = 0.35f), FraxColors.GoldLight.copy(alpha = 0.65f))), RoundedCornerShape(24.dp))
        )

        Spacer(Modifier.height(16.dp))
        Text("Frax", fontSize = 34.sp, fontWeight = FontWeight.ExtraBold, fontFamily = OutfitFont, color = FraxColors.InkPrimary)
        Text("Private Wealth & Liquid Glass Vault", fontSize = 13.sp, color = FraxColors.InkSecondary)

        Spacer(Modifier.height(24.dp))

        Column(
            modifier = Modifier
                .fillMaxWidth()
                .fraxGlassCard(cornerRadius = 28.dp, glowColor = FraxColors.GoldLight)
                .padding(20.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(CircleShape)
                    .background(Color.White.copy(alpha = 0.07f))
                    .padding(4.dp),
                horizontalArrangement = Arrangement.spacedBy(4.dp)
            ) {
                Box(
                    modifier = Modifier
                        .weight(1f)
                        .clip(CircleShape)
                        .background(if (isRegister) FraxColors.GoldLight else Color.Transparent)
                        .clickable { isRegister = true }
                        .padding(vertical = 10.dp),
                    contentAlignment = Alignment.Center
                ) {
                    Text("Buat Brankas", fontSize = 13.sp, fontWeight = FontWeight.Bold, color = if (isRegister) FraxColors.Obsidian else Color.White.copy(alpha = 0.68f))
                }
                Box(
                    modifier = Modifier
                        .weight(1f)
                        .clip(CircleShape)
                        .background(if (!isRegister) FraxColors.GoldLight else Color.Transparent)
                        .clickable { isRegister = false }
                        .padding(vertical = 10.dp),
                    contentAlignment = Alignment.Center
                ) {
                    Text("Masuk", fontSize = 13.sp, fontWeight = FontWeight.Bold, color = if (!isRegister) FraxColors.Obsidian else Color.White.copy(alpha = 0.68f))
                }
            }

            val darkFieldColors = OutlinedTextFieldDefaults.colors(
                focusedTextColor = Color.White,
                unfocusedTextColor = Color.White,
                focusedContainerColor = Color.White.copy(alpha = 0.09f),
                unfocusedContainerColor = Color.White.copy(alpha = 0.07f),
                focusedBorderColor = FraxColors.GoldLight,
                unfocusedBorderColor = Color.White.copy(alpha = 0.14f),
                cursorColor = FraxColors.GoldLight
            )

            if (isRegister) {
                OutlinedTextField(
                    value = name,
                    onValueChange = { name = it },
                    placeholder = { Text("Nama Tampilan", color = Color.White.copy(alpha = 0.5f)) },
                    singleLine = true,
                    shape = RoundedCornerShape(14.dp),
                    modifier = Modifier.fillMaxWidth(),
                    colors = darkFieldColors
                )
            }

            OutlinedTextField(
                value = email,
                onValueChange = { email = it },
                placeholder = { Text("Email", color = Color.White.copy(alpha = 0.5f)) },
                singleLine = true,
                shape = RoundedCornerShape(14.dp),
                modifier = Modifier.fillMaxWidth(),
                colors = darkFieldColors
            )

            OutlinedTextField(
                value = password,
                onValueChange = { password = it },
                placeholder = { Text("Kata Sandi Brankas", color = Color.White.copy(alpha = 0.5f)) },
                visualTransformation = PasswordVisualTransformation(),
                singleLine = true,
                shape = RoundedCornerShape(14.dp),
                modifier = Modifier.fillMaxWidth(),
                colors = darkFieldColors
            )

            if (errorMsg != null) {
                Text(errorMsg!!, color = Color(0xFFFCA5A5), fontSize = 12.sp)
            }

            Button(
                onClick = {
                    val clean = email.trim()
                    if (!clean.contains("@") || password.length < 4) {
                        errorMsg = "Masukkan email valid & sandi minimal 4 karakter."
                    } else if (isRegister) {
                        vm.register(clean, name, password)
                    } else if (!vm.login(clean, password)) {
                        errorMsg = "Akun belum terdaftar di perangkat ini."
                    }
                },
                modifier = Modifier.fillMaxWidth().height(52.dp),
                shape = CircleShape,
                colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)
            ) {
                Text(if (isRegister) "Buat Akun & Kunci Brankas" else "Masuk ke Frax", fontWeight = FontWeight.Bold)
            }
        }

        Spacer(Modifier.height(18.dp))

        Box(
            modifier = Modifier
                .fraxGlassCard(cornerRadius = 24.dp)
                .clickable { showRestore = true }
                .padding(horizontal = 20.dp, vertical = 13.dp)
        ) {
            Text("Pindah HP? Pulihkan Vault Terenkripsi (FRAX1)", fontSize = 13.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.GoldLight)
        }
    }

    if (showRestore) {
        AlertDialog(
            onDismissRequest = { showRestore = false },
            containerColor = FraxColors.GlassSurface,
            title = { Text("Pulihkan Vault Lintas HP", color = FraxColors.InkPrimary) },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(value = restoreToken, onValueChange = { restoreToken = it }, label = { Text("Token FRAX1:...") }, maxLines = 4)
                    OutlinedTextField(value = restorePass, onValueChange = { restorePass = it }, label = { Text("Passphrase") }, visualTransformation = PasswordVisualTransformation())
                }
            },
            confirmButton = {
                Button(onClick = {
                    if (vm.restoreVaultToken(restoreToken, restorePass)) {
                        vm.register(email.ifBlank { "restored@frax.app" }, "Frax Member", password.ifBlank { restorePass })
                        showRestore = false
                    } else { errorMsg = "Token atau passphrase salah." }
                }, colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)) { Text("Pulihkan") }
            },
            dismissButton = { TextButton(onClick = { showRestore = false }) { Text("Batal") } }
        )
    }
}

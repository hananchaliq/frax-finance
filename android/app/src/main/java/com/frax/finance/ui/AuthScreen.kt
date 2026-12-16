package com.frax.finance.ui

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
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.frax.finance.theme.FraxColors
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
            .background(FraxColors.Pearl)
            .verticalScroll(rememberScrollState())
            .padding(24.dp),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        Spacer(Modifier.height(36.dp))

        Box(
            modifier = Modifier
                .size(84.dp)
                .clip(RoundedCornerShape(26.dp))
                .background(FraxColors.Obsidian)
                .border(1.5.dp, FraxColors.Gold, RoundedCornerShape(26.dp)),
            contentAlignment = Alignment.Center
        ) {
            Text(
                text = "F",
                fontSize = 42.sp,
                fontWeight = FontWeight.ExtraBold,
                fontFamily = com.frax.finance.theme.OutfitFont,
                color = FraxColors.GoldLight
            )
        }

        Spacer(Modifier.height(14.dp))
        Text("Frax", fontSize = 32.sp, fontWeight = FontWeight.ExtraBold, fontFamily = com.frax.finance.theme.OutfitFont, color = FraxColors.Obsidian)
        Text("Private Wealth & Real-Time Vault", fontSize = 13.sp, color = FraxColors.Muted)

        Spacer(Modifier.height(24.dp))

        Column(
            modifier = Modifier
                .fillMaxWidth()
                .clip(RoundedCornerShape(28.dp))
                .background(FraxColors.Obsidian)
                .border(1.dp, FraxColors.Gold.copy(alpha = 0.4f), RoundedCornerShape(28.dp))
                .padding(20.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(CircleShape)
                    .background(Color.White.copy(alpha = 0.1f))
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
                    Text("Buat Brankas", fontSize = 13.sp, fontWeight = FontWeight.Bold, color = if (isRegister) FraxColors.Obsidian else Color.White.copy(alpha = 0.72f))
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
                    Text("Masuk", fontSize = 13.sp, fontWeight = FontWeight.Bold, color = if (!isRegister) FraxColors.Obsidian else Color.White.copy(alpha = 0.72f))
                }
            }

            val darkFieldColors = OutlinedTextFieldDefaults.colors(
                focusedTextColor = Color.White,
                unfocusedTextColor = Color.White,
                focusedContainerColor = Color.White.copy(alpha = 0.12f),
                unfocusedContainerColor = Color.White.copy(alpha = 0.09f),
                focusedBorderColor = FraxColors.GoldLight,
                unfocusedBorderColor = Color.White.copy(alpha = 0.18f),
                cursorColor = FraxColors.GoldLight
            )

            if (isRegister) {
                OutlinedTextField(
                    value = name,
                    onValueChange = { name = it },
                    placeholder = { Text("Nama Tampilan", color = Color.White.copy(alpha = 0.55f)) },
                    singleLine = true,
                    shape = RoundedCornerShape(14.dp),
                    modifier = Modifier.fillMaxWidth(),
                    colors = darkFieldColors
                )
            }

            OutlinedTextField(
                value = email,
                onValueChange = { email = it },
                placeholder = { Text("Email", color = Color.White.copy(alpha = 0.55f)) },
                singleLine = true,
                shape = RoundedCornerShape(14.dp),
                modifier = Modifier.fillMaxWidth(),
                colors = darkFieldColors
            )

            OutlinedTextField(
                value = password,
                onValueChange = { password = it },
                placeholder = { Text("Kata Sandi Brankas", color = Color.White.copy(alpha = 0.55f)) },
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

        Spacer(Modifier.height(16.dp))

        OutlinedButton(
            onClick = { showRestore = true },
            shape = CircleShape
        ) {
            Text("Pindah HP? Pulihkan Vault (FRAX1)", color = FraxColors.Obsidian)
        }
    }

    if (showRestore) {
        AlertDialog(
            onDismissRequest = { showRestore = false },
            title = { Text("Pulihkan Vault Lintas HP") },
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
                    } else {
                        errorMsg = "Token atau passphrase salah."
                    }
                }) { Text("Pulihkan") }
            },
            dismissButton = { TextButton(onClick = { showRestore = false }) { Text("Batal") } }
        )
    }
}

package com.polinela.inventra.ui.screens

import android.widget.Toast
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.polinela.inventra.data.model.User
import com.polinela.inventra.data.model.UserRole
import com.polinela.inventra.ui.components.BlackPillButton
import com.polinela.inventra.ui.components.LimePillButton
import com.polinela.inventra.ui.theme.*
import kotlinx.coroutines.launch

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun LoginScreen(
    onLoginSuccess: (User) -> Unit,
    onPerformLogin: suspend (String, String, UserRole) -> User?,
    onRegisterMahasiswa: suspend (String, String, String, String, String, String) -> User
) {
    val context = LocalContext.current
    val coroutineScope = rememberCoroutineScope()
    var selectedRoleTab by remember { mutableStateOf(UserRole.MAHASISWA) }
    var isRegisterMode by remember { mutableStateOf(false) }

    // Input States
    var identifierInput by remember { mutableStateOf("") }
    var passwordInput by remember { mutableStateOf("") }

    // Register Inputs (Khusus Mahasiswa)
    var regName by remember { mutableStateOf("") }
    var regNim by remember { mutableStateOf("") }
    var regEmail by remember { mutableStateOf("") }
    var regProdi by remember { mutableStateOf("Teknologi Rekayasa Internet (TRI)") }
    var regJurusan by remember { mutableStateOf("Teknologi Informasi") }
    var regPhone by remember { mutableStateOf("") }

    val prodiOptions = listOf(
        "Teknologi Rekayasa Internet (TRI)",
        "Teknologi Rekayasa Perangkat Lunak (TRPL)",
        "D3 Manajemen Informatika (MI)",
        "Akuntansi Perpajakan",
        "Mekanisasi Pertanian",
        "Perjalanan Wisata",
        "Produksi Tanaman Pangan"
    )

    var expandedProdiDropdown by remember { mutableStateOf(false) }

    Scaffold(
        containerColor = BgMain
    ) { padding ->
        LazyColumn(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .padding(horizontal = 24.dp),
            contentPadding = PaddingValues(top = 36.dp, bottom = 40.dp),
            verticalArrangement = Arrangement.spacedBy(18.dp),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            // Header Logo & Title
            item {
                Box(
                    modifier = Modifier
                        .size(64.dp)
                        .clip(CircleShape)
                        .background(DeepBlack),
                    contentAlignment = Alignment.Center
                ) {
                    Icon(
                        imageVector = Icons.Default.Inventory2,
                        contentDescription = null,
                        tint = LimeGreen,
                        modifier = Modifier.size(34.dp)
                    )
                }
                Spacer(modifier = Modifier.height(14.dp))
                Text(
                    text = "INVENTRA",
                    fontSize = 26.sp,
                    fontWeight = FontWeight.Black,
                    letterSpacing = 2.sp,
                    color = DeepBlack
                )
                Text(
                    text = "Laboratorium Prodi D3 Manajemen Informatika",
                    fontSize = 12.5.sp,
                    fontWeight = FontWeight.SemiBold,
                    color = TextGray
                )
            }

            // Role Toggle Pill (Mahasiswa vs Admin Lab MI)
            item {
                Surface(
                    shape = RoundedCornerShape(30.dp),
                    color = SurfaceMuted,
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Row(
                        modifier = Modifier.padding(4.dp),
                        horizontalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        // Tab Mahasiswa
                        Box(
                            modifier = Modifier
                                .weight(1f)
                                .clip(RoundedCornerShape(26.dp))
                                .background(if (selectedRoleTab == UserRole.MAHASISWA) LimeGreen else Color.Transparent)
                                .clickable {
                                    selectedRoleTab = UserRole.MAHASISWA
                                    identifierInput = "22753051" // Pre-fill sample NIM TRI
                                    passwordInput = "123456"
                                    isRegisterMode = false
                                }
                                .padding(vertical = 10.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Icon(
                                    Icons.Default.School,
                                    contentDescription = null,
                                    tint = if (selectedRoleTab == UserRole.MAHASISWA) DeepBlack else TextGray,
                                    modifier = Modifier.size(16.dp)
                                )
                                Spacer(modifier = Modifier.width(6.dp))
                                Text(
                                    text = "Mahasiswa",
                                    fontSize = 13.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = if (selectedRoleTab == UserRole.MAHASISWA) DeepBlack else TextGray
                                )
                            }
                        }

                        // Tab Admin Lab MI
                        Box(
                            modifier = Modifier
                                .weight(1f)
                                .clip(RoundedCornerShape(26.dp))
                                .background(if (selectedRoleTab == UserRole.ADMIN) DeepBlack else Color.Transparent)
                                .clickable {
                                    selectedRoleTab = UserRole.ADMIN
                                    identifierInput = "admin.mi@polinela.ac.id"
                                    passwordInput = "admin"
                                    isRegisterMode = false
                                }
                                .padding(vertical = 10.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Icon(
                                    Icons.Default.AdminPanelSettings,
                                    contentDescription = null,
                                    tint = if (selectedRoleTab == UserRole.ADMIN) LimeGreen else TextGray,
                                    modifier = Modifier.size(16.dp)
                                )
                                Spacer(modifier = Modifier.width(6.dp))
                                Text(
                                    text = "Admin Lab MI",
                                    fontSize = 13.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = if (selectedRoleTab == UserRole.ADMIN) LimeGreen else TextGray
                                )
                            }
                        }
                    }
                }
            }

            // Info Banner Sesuai Peran
            item {
                Surface(
                    shape = RoundedCornerShape(16.dp),
                    color = if (selectedRoleTab == UserRole.MAHASISWA) LimeGreenBg else SurfaceWhite,
                    border = BorderStroke(1.dp, if (selectedRoleTab == UserRole.MAHASISWA) LimeGreenDark.copy(alpha = 0.5f) else BorderSubtle),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Row(
                        modifier = Modifier.padding(14.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Icon(
                            if (selectedRoleTab == UserRole.MAHASISWA) Icons.Default.Info else Icons.Default.Security,
                            contentDescription = null,
                            tint = if (selectedRoleTab == UserRole.MAHASISWA) DeepBlack else StatusBlue,
                            modifier = Modifier.size(22.dp)
                        )
                        Spacer(modifier = Modifier.width(10.dp))
                        Column {
                            if (selectedRoleTab == UserRole.MAHASISWA) {
                                Text(
                                    text = "Peminjaman Alat Lintas Prodi",
                                    fontSize = 12.5.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = DeepBlack
                                )
                                Text(
                                    text = "Mahasiswa prodi apa pun (TRI, TRPL, Akuntansi, dll.) dapat meminjam alat milik Lab Manajemen Informatika.",
                                    fontSize = 11.sp,
                                    color = CharcoalGray,
                                    lineHeight = 15.sp
                                )
                            } else {
                                Text(
                                    text = "Otoritas Pengelola Lab MI",
                                    fontSize = 12.5.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = DeepBlack
                                )
                                Text(
                                    text = "Admin tunggal pengelola inventaris Lab D3 Manajemen Informatika (validasi approval & kontrol stok alat).",
                                    fontSize = 11.sp,
                                    color = TextGray,
                                    lineHeight = 15.sp
                                )
                            }
                        }
                    }
                }
            }

            // FORM LOGIN ATAU REGISTER
            if (selectedRoleTab == UserRole.MAHASISWA && isRegisterMode) {
                // Form Registrasi Mahasiswa Lintas Prodi
                item {
                    Text(
                        text = "Registrasi Mahasiswa Peminjam",
                        fontSize = 15.sp,
                        fontWeight = FontWeight.Bold,
                        color = DeepBlack,
                        modifier = Modifier.fillMaxWidth()
                    )
                }

                item {
                    OutlinedTextField(
                        value = regName,
                        onValueChange = { regName = it },
                        label = { Text("Nama Lengkap") },
                        placeholder = { Text("Contoh: Rian Pratama") },
                        modifier = Modifier.fillMaxWidth(),
                        shape = RoundedCornerShape(14.dp)
                    )
                }

                item {
                    OutlinedTextField(
                        value = regNim,
                        onValueChange = { regNim = it },
                        label = { Text("NIM Mahasiswa") },
                        placeholder = { Text("Contoh: 22753051") },
                        modifier = Modifier.fillMaxWidth(),
                        shape = RoundedCornerShape(14.dp)
                    )
                }

                // Dropdown Pilihan Asal Prodi
                item {
                    ExposedDropdownMenuBox(
                        expanded = expandedProdiDropdown,
                        onExpandedChange = { expandedProdiDropdown = !expandedProdiDropdown },
                        modifier = Modifier.fillMaxWidth()
                    ) {
                        OutlinedTextField(
                            value = regProdi,
                            onValueChange = {},
                            readOnly = true,
                            label = { Text("Asal Program Studi") },
                            trailingIcon = { ExposedDropdownMenuDefaults.TrailingIcon(expanded = expandedProdiDropdown) },
                            modifier = Modifier.menuAnchor().fillMaxWidth(),
                            shape = RoundedCornerShape(14.dp)
                        )
                        ExposedDropdownMenu(
                            expanded = expandedProdiDropdown,
                            onDismissRequest = { expandedProdiDropdown = false }
                        ) {
                            prodiOptions.forEach { prodi ->
                                DropdownMenuItem(
                                    text = { Text(prodi, fontSize = 12.5.sp) },
                                    onClick = {
                                        regProdi = prodi
                                        regJurusan = if (prodi.contains("Akuntansi")) "Ekonomi dan Bisnis" else "Teknologi Informasi"
                                        expandedProdiDropdown = false
                                    }
                                )
                            }
                        }
                    }
                }

                item {
                    OutlinedTextField(
                        value = regEmail,
                        onValueChange = { regEmail = it },
                        label = { Text("Email Kampus Polinela") },
                        placeholder = { Text("nama@polinela.ac.id") },
                        modifier = Modifier.fillMaxWidth(),
                        shape = RoundedCornerShape(14.dp)
                    )
                }

                item {
                    OutlinedTextField(
                        value = regPhone,
                        onValueChange = { regPhone = it },
                        label = { Text("Nomor WhatsApp Aktif") },
                        placeholder = { Text("0812xxxxxxxx") },
                        modifier = Modifier.fillMaxWidth(),
                        shape = RoundedCornerShape(14.dp)
                    )
                }

                item {
                    LimePillButton(
                        text = "Daftar & Masuk ke Sistem",
                        onClick = {
                            if (regName.isBlank() || regNim.isBlank() || regEmail.isBlank()) {
                                Toast.makeText(context, "Nama, NIM, dan Email wajib diisi!", Toast.LENGTH_SHORT).show()
                            } else {
                                coroutineScope.launch {
                                    val newUser = onRegisterMahasiswa(regName, regNim, regEmail, regProdi, regJurusan, regPhone)
                                    onLoginSuccess(newUser)
                                    Toast.makeText(context, "Selamat datang, ${newUser.name} dari ${newUser.unitName}!", Toast.LENGTH_LONG).show()
                                }
                            }
                        },
                        modifier = Modifier.fillMaxWidth()
                    )
                }

                item {
                    TextButton(onClick = { isRegisterMode = false }) {
                        Text("Sudah punya akun / Gunakan akun terdaftar", color = DeepBlack, fontWeight = FontWeight.SemiBold, fontSize = 12.sp)
                    }
                }

            } else {
                // Form Login Biasa
                item {
                    OutlinedTextField(
                        value = identifierInput,
                        onValueChange = { identifierInput = it },
                        label = {
                            Text(if (selectedRoleTab == UserRole.MAHASISWA) "NIM atau Email Kampus" else "NIP / Email Admin MI")
                        },
                        placeholder = {
                            Text(if (selectedRoleTab == UserRole.MAHASISWA) "22753051" else "admin.mi@polinela.ac.id")
                        },
                        leadingIcon = {
                            Icon(Icons.Default.Person, contentDescription = null, tint = TextGray)
                        },
                        modifier = Modifier.fillMaxWidth(),
                        shape = RoundedCornerShape(14.dp)
                    )
                }

                item {
                    OutlinedTextField(
                        value = passwordInput,
                        onValueChange = { passwordInput = it },
                        label = { Text("Kata Sandi") },
                        visualTransformation = PasswordVisualTransformation(),
                        leadingIcon = {
                            Icon(Icons.Default.Lock, contentDescription = null, tint = TextGray)
                        },
                        modifier = Modifier.fillMaxWidth(),
                        shape = RoundedCornerShape(14.dp)
                    )
                }

                item {
                    if (selectedRoleTab == UserRole.MAHASISWA) {
                        LimePillButton(
                            text = "Masuk sebagai Mahasiswa",
                            onClick = {
                                coroutineScope.launch {
                                    val user = onPerformLogin(identifierInput, passwordInput, UserRole.MAHASISWA)
                                    if (user != null) {
                                        onLoginSuccess(user)
                                        Toast.makeText(context, "Berhasil masuk: ${user.name} (${user.unitName})", Toast.LENGTH_SHORT).show()
                                    } else {
                                        Toast.makeText(context, "NIM atau akun tidak ditemukan!", Toast.LENGTH_SHORT).show()
                                    }
                                }
                            },
                            modifier = Modifier.fillMaxWidth(),
                            icon = Icons.Default.Login
                        )
                    } else {
                        BlackPillButton(
                            text = "Masuk sebagai Admin Lab MI",
                            onClick = {
                                coroutineScope.launch {
                                    val user = onPerformLogin(identifierInput, passwordInput, UserRole.ADMIN)
                                    if (user != null) {
                                        onLoginSuccess(user)
                                        Toast.makeText(context, "Selamat bertugas, Administrator Lab MI!", Toast.LENGTH_SHORT).show()
                                    } else {
                                        Toast.makeText(context, "Akun Admin Lab MI tidak valid!", Toast.LENGTH_SHORT).show()
                                    }
                                }
                            },
                            modifier = Modifier.fillMaxWidth(),
                            icon = Icons.Default.AdminPanelSettings
                        )
                    }
                }

                if (selectedRoleTab == UserRole.MAHASISWA) {
                    item {
                        TextButton(onClick = { isRegisterMode = true }) {
                            Text("Mahasiswa baru? Daftarkan Identitas Kamu di Sini", color = DeepBlack, fontWeight = FontWeight.Bold, fontSize = 12.sp)
                        }
                    }
                }

                // Quick Demo Preset Accounts
                item {
                    HorizontalDivider(color = BorderSubtle)
                    Spacer(modifier = Modifier.height(4.dp))
                    Text(
                        text = "Akun Demo Cepat (1-Klik untuk Uji Coba)",
                        fontSize = 12.sp,
                        fontWeight = FontWeight.Bold,
                        color = TextGray
                    )
                }

                if (selectedRoleTab == UserRole.MAHASISWA) {
                    item {
                        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            // Preset 1: Rian Pratama (TRI)
                            OutlinedButton(
                                onClick = {
                                    identifierInput = "22753051"
                                    passwordInput = "123456"
                                },
                                shape = RoundedCornerShape(16.dp),
                                modifier = Modifier.weight(1f),
                                contentPadding = PaddingValues(horizontal = 8.dp, vertical = 6.dp)
                            ) {
                                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                                    Text("Rian Pratama", fontSize = 11.5.sp, fontWeight = FontWeight.Bold, color = DeepBlack)
                                    Text("Prodi TRI", fontSize = 10.sp, color = TextGray)
                                }
                            }

                            // Preset 2: Dimas (TRPL)
                            OutlinedButton(
                                onClick = {
                                    identifierInput = "23753088"
                                    passwordInput = "123456"
                                },
                                shape = RoundedCornerShape(16.dp),
                                modifier = Modifier.weight(1f),
                                contentPadding = PaddingValues(horizontal = 8.dp, vertical = 6.dp)
                            ) {
                                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                                    Text("Dimas Surya", fontSize = 11.5.sp, fontWeight = FontWeight.Bold, color = DeepBlack)
                                    Text("Prodi TRPL", fontSize = 10.sp, color = TextGray)
                                }
                            }
                        }
                    }

                    item {
                        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            // Preset 3: Siti (Akuntansi)
                            OutlinedButton(
                                onClick = {
                                    identifierInput = "22751042"
                                    passwordInput = "123456"
                                },
                                shape = RoundedCornerShape(16.dp),
                                modifier = Modifier.weight(1f),
                                contentPadding = PaddingValues(horizontal = 8.dp, vertical = 6.dp)
                            ) {
                                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                                    Text("Siti Nurhaliza", fontSize = 11.5.sp, fontWeight = FontWeight.Bold, color = DeepBlack)
                                    Text("Akuntansi", fontSize = 10.sp, color = TextGray)
                                }
                            }

                            // Preset 4: Fadhil (MI)
                            OutlinedButton(
                                onClick = {
                                    identifierInput = "22753018"
                                    passwordInput = "123456"
                                },
                                shape = RoundedCornerShape(16.dp),
                                modifier = Modifier.weight(1f),
                                contentPadding = PaddingValues(horizontal = 8.dp, vertical = 6.dp)
                            ) {
                                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                                    Text("Fadhil R.", fontSize = 11.5.sp, fontWeight = FontWeight.Bold, color = DeepBlack)
                                    Text("Prodi MI", fontSize = 10.sp, color = TextGray)
                                }
                            }
                        }
                    }
                } else {
                    item {
                        OutlinedButton(
                            onClick = {
                                identifierInput = "admin.mi@polinela.ac.id"
                                passwordInput = "admin"
                            },
                            shape = RoundedCornerShape(16.dp),
                            modifier = Modifier.fillMaxWidth()
                        ) {
                            Text("Auto-Fill Akun Admin Lab MI (admin.mi@polinela.ac.id)", fontSize = 12.sp, fontWeight = FontWeight.Bold, color = DeepBlack)
                        }
                    }
                }
            }
        }
    }
}


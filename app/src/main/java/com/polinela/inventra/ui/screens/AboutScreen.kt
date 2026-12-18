package com.polinela.inventra.ui.screens

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.School
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.polinela.inventra.ui.theme.*

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AboutScreen(onBack: () -> Unit) {
    Scaffold(
        containerColor = BgMain,
        topBar = {
            TopAppBar(
                title = {
                    Text(
                        text = "Tentang Aplikasi",
                        fontSize = 18.sp,
                        fontWeight = FontWeight.Black,
                        color = DeepBlack
                    )
                },
                navigationIcon = {
                    IconButton(onClick = onBack) {
                        Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Kembali", tint = DeepBlack)
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = SurfaceWhite)
            )
        }
    ) { padding ->
        LazyColumn(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .padding(horizontal = 18.dp),
            contentPadding = PaddingValues(top = 16.dp, bottom = 40.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            item {
                Card(
                    modifier = Modifier.fillMaxWidth(),
                    shape = RoundedCornerShape(24.dp),
                    colors = CardDefaults.cardColors(containerColor = DeepBlack)
                ) {
                    Column(
                        modifier = Modifier.padding(22.dp),
                        horizontalAlignment = Alignment.CenterHorizontally
                    ) {
                        Icon(Icons.Default.School, contentDescription = null, tint = LimeGreen, modifier = Modifier.size(48.dp))
                        Spacer(modifier = Modifier.height(10.dp))
                        Text(text = "INVENTRA", fontSize = 22.sp, fontWeight = FontWeight.Black, color = SurfaceWhite, letterSpacing = 2.sp)
                        Text(text = "Laboratorium Prodi D3 Manajemen Informatika", fontSize = 12.sp, color = LimeGreen)
                        Spacer(modifier = Modifier.height(6.dp))
                        Surface(
                            shape = RoundedCornerShape(12.dp),
                            color = LimeGreen.copy(alpha = 0.2f)
                        ) {
                            Text(
                                text = "Peminjaman Alat Terpadu Lintas Prodi",
                                fontSize = 11.sp,
                                fontWeight = FontWeight.Bold,
                                color = LimeGreen,
                                modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp)
                            )
                        }
                    }
                }
            }

            item {
                Card(
                    modifier = Modifier.fillMaxWidth(),
                    shape = RoundedCornerShape(20.dp),
                    colors = CardDefaults.cardColors(containerColor = SurfaceWhite),
                    border = BorderStroke(1.dp, BorderSubtle)
                ) {
                    Column(modifier = Modifier.padding(18.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        Text(text = "Informasi Praktikum & Akademik", fontWeight = FontWeight.Bold, fontSize = 14.sp, color = DeepBlack)
                        HorizontalDivider(color = BorderSubtle)
                        InfoRow(label = "Mata Kuliah", value = "Pemrograman Berbasis Mobile")
                        InfoRow(label = "Institusi", value = "Politeknik Negeri Lampung (POLINELA)")
                        InfoRow(label = "Jurusan", value = "Teknologi Informasi")
                        InfoRow(label = "Program Studi", value = "D3 Manajemen Informatika (Kelas MI 5B)")
                        InfoRow(label = "Dosen Pengampu", value = "Dwi Handoko, S.Kom., M.T.I.")
                    }
                }
            }

            item {
                Card(
                    modifier = Modifier.fillMaxWidth(),
                    shape = RoundedCornerShape(20.dp),
                    colors = CardDefaults.cardColors(containerColor = SurfaceWhite),
                    border = BorderStroke(1.dp, BorderSubtle)
                ) {
                    Column(modifier = Modifier.padding(18.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        Text(text = "Konsep Sistem Peminjaman", fontWeight = FontWeight.Bold, fontSize = 14.sp, color = DeepBlack)
                        HorizontalDivider(color = BorderSubtle)
                        FeatureItem("1. Admin Tunggal Lab MI", "Hanya ada 1 otoritas Admin pengelola, yaitu pengelola Lab Prodi D3 Manajemen Informatika (MI) yang memvalidasi approval semua alat.")
                        FeatureItem("2. Peminjam Lintas Program Studi", "Mahasiswa dari berbagai program studi lain (TRI, TRPL, Akuntansi, dll.) dapat mengajukan pinjam.")
                        FeatureItem("3. Validasi Stok Otomatis", "Stok inventaris otomatis berkurang saat peminjaman diajukan/disetujui dan pulih setelah dikembalikan.")
                        FeatureItem("4. Basis Data SQLite On-Device", "Bisa berjalan mandiri dan offline di HP tanpa butuh web server PHP.")
                    }
                }
            }
        }
    }
}

@Composable
private fun InfoRow(label: String, value: String) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Text(text = label, fontSize = 12.sp, color = TextGray)
        Text(text = value, fontSize = 12.sp, fontWeight = FontWeight.Bold, color = DeepBlack)
    }
}

@Composable
private fun FeatureItem(title: String, desc: String) {
    Column(modifier = Modifier.padding(vertical = 4.dp)) {
        Text(text = title, fontSize = 12.5.sp, fontWeight = FontWeight.Bold, color = DeepBlack)
        Text(text = desc, fontSize = 11.5.sp, color = TextGray)
    }
}

package com.polinela.inventra.ui.screens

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
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.polinela.inventra.data.model.User
import com.polinela.inventra.data.model.UserRole
import com.polinela.inventra.ui.components.BlackPillButton
import com.polinela.inventra.ui.components.StatusBadge
import com.polinela.inventra.ui.theme.*

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ProfileScreen(
    currentUser: User,
    onLogout: () -> Unit,
    onNavigateToAbout: () -> Unit
) {
    Scaffold(
        containerColor = BgMain,
        topBar = {
            TopAppBar(
                title = {
                    Text(
                        text = "Profil Pengguna",
                        fontSize = 18.sp,
                        fontWeight = FontWeight.Black,
                        color = DeepBlack
                    )
                },
                actions = {
                    IconButton(onClick = onNavigateToAbout) {
                        Icon(Icons.Default.Info, contentDescription = "Tentang Aplikasi", tint = DeepBlack)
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
            contentPadding = PaddingValues(top = 16.dp, bottom = 100.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            // Profile Card
            item {
                Card(
                    modifier = Modifier.fillMaxWidth(),
                    shape = RoundedCornerShape(24.dp),
                    colors = CardDefaults.cardColors(containerColor = SurfaceWhite),
                    border = BorderStroke(1.dp, BorderSubtle)
                ) {
                    Column(
                        modifier = Modifier.padding(22.dp),
                        horizontalAlignment = Alignment.CenterHorizontally
                    ) {
                        Box(
                            modifier = Modifier
                                .size(72.dp)
                                .clip(CircleShape)
                                .background(if (currentUser.role == UserRole.ADMIN) DeepBlack else LimeGreen),
                            contentAlignment = Alignment.Center
                        ) {
                            Icon(
                                if (currentUser.role == UserRole.ADMIN) Icons.Default.AdminPanelSettings else Icons.Default.Person,
                                contentDescription = null,
                                tint = if (currentUser.role == UserRole.ADMIN) LimeGreen else DeepBlack,
                                modifier = Modifier.size(38.dp)
                            )
                        }

                        Spacer(modifier = Modifier.height(14.dp))
                        Text(text = currentUser.name, fontSize = 18.sp, fontWeight = FontWeight.Black, color = DeepBlack)
                        Text(text = "${currentUser.identifier} • ${currentUser.email}", fontSize = 12.sp, color = TextGray)

                        Spacer(modifier = Modifier.height(8.dp))
                        StatusBadge(
                            label = currentUser.role.label,
                            color = DeepBlack,
                            backgroundColor = if (currentUser.role == UserRole.ADMIN) LimeGreen else LimeGreenBg
                        )

                        Spacer(modifier = Modifier.height(18.dp))
                        HorizontalDivider(color = BorderSubtle)
                        Spacer(modifier = Modifier.height(16.dp))

                        InfoRow(label = "Asal Program Studi", value = currentUser.unitName)
                        Spacer(modifier = Modifier.height(8.dp))
                        InfoRow(label = "Jurusan Kampus", value = currentUser.department)
                        Spacer(modifier = Modifier.height(8.dp))
                        InfoRow(label = "Nomor WhatsApp", value = currentUser.phone)
                    }
                }
            }

            // Quick Actions
            item {
                Card(
                    modifier = Modifier.fillMaxWidth(),
                    shape = RoundedCornerShape(20.dp),
                    colors = CardDefaults.cardColors(containerColor = SurfaceWhite),
                    border = BorderStroke(1.dp, BorderSubtle)
                ) {
                    Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                        Text(text = "Pengaturan Akun", fontWeight = FontWeight.Bold, fontSize = 14.sp, color = DeepBlack)
                        HorizontalDivider(color = BorderSubtle)

                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .clickable { onNavigateToAbout() }
                                .padding(vertical = 4.dp),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Icon(Icons.Default.School, contentDescription = null, tint = DeepBlack, modifier = Modifier.size(20.dp))
                                Spacer(modifier = Modifier.width(10.dp))
                                Text(text = "Tentang Sistem & D3 Manajemen Informatika", fontSize = 13.sp, color = DeepBlack)
                            }
                            Icon(Icons.Default.ChevronRight, contentDescription = null, tint = TextGray)
                        }

                        Spacer(modifier = Modifier.height(8.dp))

                        // Tombol Logout / Ganti Akun
                        BlackPillButton(
                            text = "Keluar / Ganti Akun",
                            onClick = onLogout,
                            modifier = Modifier.fillMaxWidth(),
                            icon = Icons.Default.Logout
                        )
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

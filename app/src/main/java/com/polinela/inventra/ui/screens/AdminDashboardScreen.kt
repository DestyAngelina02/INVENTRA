package com.polinela.inventra.ui.screens

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.polinela.inventra.data.model.*
import com.polinela.inventra.ui.components.BlackPillButton
import com.polinela.inventra.ui.components.LoanCard
import com.polinela.inventra.ui.components.MetricCard
import com.polinela.inventra.ui.components.StatusBadge
import com.polinela.inventra.ui.theme.*

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AdminDashboardScreen(
    stats: SystemStats,
    pendingLoans: List<Loan>,
    allUsers: List<User>,
    onApproveLoan: (Loan) -> Unit,
    onRejectLoan: (Loan, String) -> Unit,
    onToggleUserStatus: (User) -> Unit
) {
    var selectedTab by remember { mutableIntStateOf(0) }
    var rejectingLoan by remember { mutableStateOf<Loan?>(null) }
    var rejectReason by remember { mutableStateOf("Jadwal lab bertabrakan dengan praktikum mahasiswa MI.") }

    Scaffold(
        containerColor = BgMain,
        topBar = {
            TopAppBar(
                title = {
                    Column {
                        Text(
                            text = "Pusat Approval Lab MI",
                            fontSize = 18.sp,
                            fontWeight = FontWeight.Black,
                            color = DeepBlack
                        )
                        Text(
                            text = "Admin Prodi D3 Manajemen Informatika",
                            fontSize = 11.5.sp,
                            color = TextGray
                        )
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
            // Metrics Section
            item {
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    MetricCard(
                        title = "Menunggu Approval",
                        value = "${pendingLoans.size}",
                        icon = Icons.Default.PendingActions,
                        isHighlighted = pendingLoans.isNotEmpty(),
                        modifier = Modifier.weight(1f)
                    )
                    MetricCard(
                        title = "Sedang Dipinjam",
                        value = "${stats.activeLoans}",
                        icon = Icons.Default.AssignmentTurnedIn,
                        modifier = Modifier.weight(1f)
                    )
                }
            }

            // Tab Selector
            item {
                Surface(
                    shape = RoundedCornerShape(24.dp),
                    color = SurfaceMuted,
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Row(
                        modifier = Modifier.padding(4.dp),
                        horizontalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        // Tab Approval
                        Box(
                            modifier = Modifier
                                .weight(1f)
                                .clip(RoundedCornerShape(20.dp))
                                .clickable { selectedTab = 0 }
                                .padding(vertical = 10.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            Text(
                                text = "Persetujuan Pinjam (${pendingLoans.size})",
                                fontSize = 12.sp,
                                fontWeight = FontWeight.Bold,
                                color = if (selectedTab == 0) DeepBlack else TextGray
                            )
                        }

                        // Tab Mahasiswa
                        Box(
                            modifier = Modifier
                                .weight(1f)
                                .clip(RoundedCornerShape(20.dp))
                                .clickable { selectedTab = 1 }
                                .padding(vertical = 10.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            Text(
                                text = "Daftar Mahasiswa (${allUsers.filter { it.role == UserRole.MAHASISWA }.size})",
                                fontSize = 12.sp,
                                fontWeight = FontWeight.Bold,
                                color = if (selectedTab == 1) DeepBlack else TextGray
                            )
                        }
                    }
                }
            }

            if (selectedTab == 0) {
                if (pendingLoans.isEmpty()) {
                    item {
                        Box(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(vertical = 50.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                                Icon(Icons.Default.CheckCircleOutline, contentDescription = null, tint = StatusGreen, modifier = Modifier.size(40.dp))
                                Spacer(modifier = Modifier.height(8.dp))
                                Text(text = "Semua pengajuan peminjaman sudah diproses!", fontSize = 13.sp, fontWeight = FontWeight.Bold, color = DeepBlack)
                                Text(text = "Tidak ada antrean pinjam yang tertunda.", fontSize = 11.5.sp, color = TextGray)
                            }
                        }
                    }
                } else {
                    items(pendingLoans) { loan ->
                        LoanCard(
                            loan = loan,
                            isAdminView = true,
                            onApprove = { onApproveLoan(loan) },
                            onReject = { rejectingLoan = loan }
                        )
                    }
                }
            } else {
                val students = allUsers.filter { it.role == UserRole.MAHASISWA }
                items(students) { user ->
                    Card(
                        modifier = Modifier.fillMaxWidth(),
                        shape = RoundedCornerShape(16.dp),
                        colors = CardDefaults.cardColors(containerColor = SurfaceWhite),
                        border = BorderStroke(1.dp, BorderSubtle)
                    ) {
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(16.dp),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Column(modifier = Modifier.weight(1f)) {
                                Text(text = user.name, fontWeight = FontWeight.Bold, fontSize = 14.sp, color = DeepBlack)
                                Text(text = "NIM: ${user.identifier} • ${user.phone}", fontSize = 12.sp, color = TextGray)
                                Spacer(modifier = Modifier.height(4.dp))
                                StatusBadge(label = "Asal: ${user.unitName}", color = DeepBlack, backgroundColor = LimeGreenBg)
                            }
                            Switch(
                                checked = user.isActive,
                                onCheckedChange = { onToggleUserStatus(user) },
                                colors = SwitchDefaults.colors(
                                    checkedThumbColor = DeepBlack,
                                    checkedTrackColor = LimeGreen
                                )
                            )
                        }
                    }
                }
            }
        }
    }

    if (rejectingLoan != null) {
        val target = rejectingLoan!!
        AlertDialog(
            onDismissRequest = { rejectingLoan = null },
            shape = RoundedCornerShape(24.dp),
            containerColor = SurfaceWhite,
            title = { Text("Tolak Pengajuan Peminjaman", fontWeight = FontWeight.Bold, fontSize = 16.sp, color = DeepBlack) },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Text(text = "Alat: ${target.itemName}", fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
                    Text(text = "Peminjam: ${target.borrowerName} (${target.borrowerUnit})", fontSize = 12.sp, color = TextGray)
                    OutlinedTextField(
                        value = rejectReason,
                        onValueChange = { rejectReason = it },
                        label = { Text("Alasan Penolakan Lab MI") },
                        modifier = Modifier.fillMaxWidth(),
                        shape = RoundedCornerShape(12.dp)
                    )
                }
            },
            confirmButton = {
                BlackPillButton(
                    text = "Konfirmasi Tolak",
                    onClick = {
                        onRejectLoan(target, rejectReason)
                        rejectingLoan = null
                    }
                )
            },
            dismissButton = {
                TextButton(onClick = { rejectingLoan = null }) { Text("Batal", color = TextGray) }
            }
        )
    }
}

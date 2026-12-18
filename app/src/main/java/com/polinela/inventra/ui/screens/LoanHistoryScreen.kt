package com.polinela.inventra.ui.screens

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.polinela.inventra.data.model.*
import com.polinela.inventra.ui.components.BlackPillButton
import com.polinela.inventra.ui.components.LimePillButton
import com.polinela.inventra.ui.components.LoanCard
import com.polinela.inventra.ui.theme.*

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun LoanHistoryScreen(
    currentUser: User,
    loans: List<Loan>,
    onReturnItem: (Loan) -> Unit,
    onConfirmPayment: (Loan, PaymentMethod) -> Unit,
    onAdminUpdatePayment: ((Loan, PaymentStatus, PaymentMethod, Double) -> Unit)? = null
) {
    var selectedFilter by remember { mutableStateOf("Semua") }
    val filters = listOf("Semua", "Menunggu Approval", "Sedang Dipinjam", "Selesai")

    // Payment Dialog State (Khusus Mahasiswa Bayar Tunai / QRIS)
    var payingLoan by remember { mutableStateOf<Loan?>(null) }
    var selectedMethod by remember { mutableStateOf(PaymentMethod.QRIS) }

    // Admin Edit Payment Dialog State
    var adminEditingPaymentLoan by remember { mutableStateOf<Loan?>(null) }
    var editPaymentStatus by remember { mutableStateOf(PaymentStatus.SUDAH_DIBAYAR) }
    var editPaymentMethod by remember { mutableStateOf(PaymentMethod.QRIS) }
    var editPaymentAmount by remember { mutableStateOf("0") }

    val relevantLoans = if (currentUser.role == UserRole.ADMIN) {
        loans
    } else {
        loans.filter { it.borrowerId == currentUser.id }
    }

    val filteredLoans = relevantLoans.filter { loan ->
        when (selectedFilter) {
            "Menunggu Approval" -> loan.status == LoanStatus.MENUNGGU
            "Sedang Dipinjam" -> loan.status == LoanStatus.SEDANG_DIPINJAM || loan.status == LoanStatus.DISETUJUI
            "Selesai" -> loan.status == LoanStatus.SELESAI || loan.status == LoanStatus.DITOLAK
            else -> true
        }
    }

    Scaffold(
        containerColor = BgMain,
        topBar = {
            TopAppBar(
                title = {
                    Text(
                        text = if (currentUser.role == UserRole.ADMIN) "Semua Riwayat Peminjaman Lab MI" else "Riwayat Peminjaman Saya",
                        fontSize = 18.sp,
                        fontWeight = FontWeight.Black,
                        color = DeepBlack
                    )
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
            verticalArrangement = Arrangement.spacedBy(14.dp)
        ) {
            // Status Filters
            item {
                LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    items(filters) { filter ->
                        val isSelected = selectedFilter == filter
                        Surface(
                            shape = RoundedCornerShape(20.dp),
                            color = if (isSelected) DeepBlack else SurfaceWhite,
                            border = BorderStroke(1.dp, if (isSelected) DeepBlack else BorderSubtle),
                            modifier = Modifier
                                .clip(RoundedCornerShape(20.dp))
                                .clickable { selectedFilter = filter }
                        ) {
                            Text(
                                text = filter,
                                fontSize = 12.sp,
                                fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Medium,
                                color = if (isSelected) LimeGreen else DeepBlack,
                                modifier = Modifier.padding(horizontal = 14.dp, vertical = 8.dp)
                            )
                        }
                    }
                }
            }

            if (filteredLoans.isEmpty()) {
                item {
                    Box(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(vertical = 50.dp),
                        contentAlignment = Alignment.Center
                    ) {
                        Text(
                            text = "Belum ada transaksi peminjaman pada filter ini.",
                            fontSize = 13.sp,
                            color = TextGray
                        )
                    }
                }
            } else {
                items(filteredLoans) { loan ->
                    LoanCard(
                        loan = loan,
                        isAdminView = currentUser.role == UserRole.ADMIN,
                        onReturn = { onReturnItem(loan) },
                        onPayClick = {
                            payingLoan = loan
                            selectedMethod = PaymentMethod.QRIS
                        },
                        onEditPaymentClick = {
                            adminEditingPaymentLoan = loan
                            editPaymentStatus = loan.paymentStatus
                            editPaymentMethod = loan.paymentMethod
                            editPaymentAmount = loan.totalCost.toInt().toString()
                        }
                    )
                }
            }
        }
    }

    // DIALOG PEMBAYARAN MAHASISWA (PILIHAN TUNAI / QRIS)
    if (payingLoan != null) {
        val target = payingLoan!!
        AlertDialog(
            onDismissRequest = { payingLoan = null },
            shape = RoundedCornerShape(24.dp),
            containerColor = SurfaceWhite,
            title = {
                Text(
                    text = "Pembayaran Peminjaman Alat",
                    fontWeight = FontWeight.Black,
                    fontSize = 17.sp,
                    color = DeepBlack
                )
            },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    Text(text = "Barang: ${target.itemName}", fontSize = 13.sp, fontWeight = FontWeight.Bold, color = DeepBlack)
                    Text(
                        text = "Total Tagihan: Rp ${String.format("%,.0f", target.totalCost)}",
                        fontSize = 15.sp,
                        fontWeight = FontWeight.Black,
                        color = StatusGreen
                    )

                    // Pilihan Metode Bayar (Pills Tunai vs QRIS)
                    Text(text = "Pilih Metode Pembayaran:", fontSize = 12.sp, fontWeight = FontWeight.Bold, color = DeepBlack)
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        // Opsi QRIS
                        Surface(
                            shape = RoundedCornerShape(16.dp),
                            color = if (selectedMethod == PaymentMethod.QRIS) LimeGreen else SurfaceMuted,
                            border = BorderStroke(1.dp, if (selectedMethod == PaymentMethod.QRIS) LimeGreenDark else BorderSubtle),
                            modifier = Modifier
                                .weight(1f)
                                .clip(RoundedCornerShape(16.dp))
                                .clickable { selectedMethod = PaymentMethod.QRIS }
                        ) {
                            Column(
                                modifier = Modifier.padding(12.dp),
                                horizontalAlignment = Alignment.CenterHorizontally
                            ) {
                                Icon(Icons.Default.QrCode2, contentDescription = null, tint = DeepBlack, modifier = Modifier.size(24.dp))
                                Spacer(modifier = Modifier.height(4.dp))
                                Text("QRIS Polinela", fontSize = 11.5.sp, fontWeight = FontWeight.Bold, color = DeepBlack)
                            }
                        }

                        // Opsi Tunai
                        Surface(
                            shape = RoundedCornerShape(16.dp),
                            color = if (selectedMethod == PaymentMethod.TUNAI) LimeGreen else SurfaceMuted,
                            border = BorderStroke(1.dp, if (selectedMethod == PaymentMethod.TUNAI) LimeGreenDark else BorderSubtle),
                            modifier = Modifier
                                .weight(1f)
                                .clip(RoundedCornerShape(16.dp))
                                .clickable { selectedMethod = PaymentMethod.TUNAI }
                        ) {
                            Column(
                                modifier = Modifier.padding(12.dp),
                                horizontalAlignment = Alignment.CenterHorizontally
                            ) {
                                Icon(Icons.Default.Payments, contentDescription = null, tint = DeepBlack, modifier = Modifier.size(24.dp))
                                Spacer(modifier = Modifier.height(4.dp))
                                Text("Tunai di Lab MI", fontSize = 11.5.sp, fontWeight = FontWeight.Bold, color = DeepBlack)
                            }
                        }
                    }

                    // Tampilan QRIS Mockup atau Petunjuk Tunai
                    if (selectedMethod == PaymentMethod.QRIS) {
                        Surface(
                            shape = RoundedCornerShape(16.dp),
                            color = SurfaceMuted,
                            border = BorderStroke(1.dp, BorderSubtle),
                            modifier = Modifier.fillMaxWidth()
                        ) {
                            Column(
                                modifier = Modifier.padding(14.dp),
                                horizontalAlignment = Alignment.CenterHorizontally
                            ) {
                                Text(text = "QRIS STANDAR PEMBAYARAN NASIONAL", fontSize = 9.sp, fontWeight = FontWeight.Black, color = DeepBlack)
                                Text(text = "A.N. LABORATORIUM D3 MANAJEMEN INFORMATIKA", fontSize = 10.sp, fontWeight = FontWeight.Bold, color = CharcoalGray)
                                Spacer(modifier = Modifier.height(8.dp))

                                // QR Code Visual Box
                                Box(
                                    modifier = Modifier
                                        .size(130.dp)
                                        .clip(RoundedCornerShape(12.dp))
                                        .background(Color.White)
                                        .padding(8.dp),
                                    contentAlignment = Alignment.Center
                                ) {
                                    Icon(
                                        Icons.Default.QrCode2,
                                        contentDescription = "QRIS Code",
                                        tint = DeepBlack,
                                        modifier = Modifier.fillMaxSize()
                                    )
                                }
                                Spacer(modifier = Modifier.height(6.dp))
                                Text(
                                    text = "Scan menggunakan GoPay, OVO, DANA, BCA, Mandiri, atau Mobile Banking apa saja.",
                                    fontSize = 10.sp,
                                    color = TextGray,
                                    textAlign = TextAlign.Center
                                )
                            }
                        }
                    } else {
                        Surface(
                            shape = RoundedCornerShape(16.dp),
                            color = SurfaceMuted,
                            modifier = Modifier.fillMaxWidth()
                        ) {
                            Column(modifier = Modifier.padding(14.dp)) {
                                Text(text = "Petunjuk Pembayaran Tunai:", fontWeight = FontWeight.Bold, fontSize = 11.5.sp, color = DeepBlack)
                                Spacer(modifier = Modifier.height(4.dp))
                                Text(
                                    text = "Silakan bayar langsung sejumlah Rp ${String.format("%,.0f", target.totalCost)} ke petugas Laboran di Ruang Pengelola Lab MI (Gedung TI Lt. 2) saat mengambil alat.",
                                    fontSize = 11.sp,
                                    color = TextGray,
                                    lineHeight = 15.sp
                                )
                            }
                        }
                    }
                }
            },
            confirmButton = {
                LimePillButton(
                    text = if (selectedMethod == PaymentMethod.QRIS) "Saya Sudah Bayar via QRIS" else "Pilih Bayar Tunai",
                    onClick = {
                        onConfirmPayment(target, selectedMethod)
                        payingLoan = null
                    },
                    modifier = Modifier.fillMaxWidth()
                )
            },
            dismissButton = {
                TextButton(onClick = { payingLoan = null }) { Text("Batal", color = TextGray) }
            }
        )
    }

    // DIALOG EDIT PEMBAYARAN KHUSUS ADMIN (BISA UBAH BIAYA, METODE & STATUS LUNAS)
    if (adminEditingPaymentLoan != null) {
        val target = adminEditingPaymentLoan!!
        AlertDialog(
            onDismissRequest = { adminEditingPaymentLoan = null },
            shape = RoundedCornerShape(24.dp),
            containerColor = SurfaceWhite,
            title = {
                Text("Kelola Pembayaran (Admin Lab MI)", fontWeight = FontWeight.Black, fontSize = 16.sp, color = DeepBlack)
            },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Text(text = "Peminjam: ${target.borrowerName} (${target.borrowerUnit})", fontSize = 12.sp, color = TextGray)

                    OutlinedTextField(
                        value = editPaymentAmount,
                        onValueChange = { editPaymentAmount = it },
                        label = { Text("Nominal Biaya Pinjam (Rp)") },
                        modifier = Modifier.fillMaxWidth(),
                        shape = RoundedCornerShape(12.dp)
                    )

                    Text(text = "Status Pembayaran:", fontSize = 12.sp, fontWeight = FontWeight.Bold, color = DeepBlack)
                    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                        PaymentStatus.values().forEach { st ->
                            val isSel = editPaymentStatus == st
                            Surface(
                                shape = RoundedCornerShape(12.dp),
                                color = if (isSel) DeepBlack else SurfaceMuted,
                                modifier = Modifier
                                    .clip(RoundedCornerShape(12.dp))
                                    .clickable { editPaymentStatus = st }
                                    .padding(horizontal = 8.dp, vertical = 6.dp)
                            ) {
                                Text(
                                    text = st.name,
                                    fontSize = 10.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = if (isSel) LimeGreen else DeepBlack
                                )
                            }
                        }
                    }

                    Text(text = "Metode Pembayaran:", fontSize = 12.sp, fontWeight = FontWeight.Bold, color = DeepBlack)
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        PaymentMethod.values().forEach { met ->
                            val isSel = editPaymentMethod == met
                            Surface(
                                shape = RoundedCornerShape(12.dp),
                                color = if (isSel) DeepBlack else SurfaceMuted,
                                modifier = Modifier
                                    .clip(RoundedCornerShape(12.dp))
                                    .clickable { editPaymentMethod = met }
                                    .padding(horizontal = 10.dp, vertical = 6.dp)
                            ) {
                                Text(
                                    text = met.name,
                                    fontSize = 10.5.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = if (isSel) LimeGreen else DeepBlack
                                )
                            }
                        }
                    }
                }
            },
            confirmButton = {
                BlackPillButton(
                    text = "Simpan Perubahan Biaya",
                    onClick = {
                        val amount = editPaymentAmount.toDoubleOrNull() ?: target.totalCost
                        onAdminUpdatePayment?.invoke(target, editPaymentStatus, editPaymentMethod, amount)
                        adminEditingPaymentLoan = null
                    }
                )
            },
            dismissButton = {
                TextButton(onClick = { adminEditingPaymentLoan = null }) { Text("Batal", color = TextGray) }
            }
        )
    }
}

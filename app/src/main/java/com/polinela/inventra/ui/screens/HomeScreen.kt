package com.polinela.inventra.ui.screens

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.polinela.inventra.data.model.*
import com.polinela.inventra.ui.components.*
import com.polinela.inventra.ui.theme.*

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun HomeScreen(
    currentUser: User,
    stats: SystemStats,
    items: List<InventoryItem>,
    onBorrowItem: (InventoryItem, String, String, String, Int) -> Unit,
    onNavigateToCatalog: () -> Unit,
    onNavigateToAdmin: () -> Unit,
    onLogout: () -> Unit
) {
    var searchQuery by remember { mutableStateOf("") }
    var selectedCategory by remember { mutableStateOf("Semua") }

    // Borrow Dialog State (Detail View ala Gambar Kanan)
    var borrowingItem by remember { mutableStateOf<InventoryItem?>(null) }
    var purpose by remember { mutableStateOf("Praktikum dan Sidang Uji Kompetensi Kampus") }
    var startDate by remember { mutableStateOf("2026-11-20") }
    var endDate by remember { mutableStateOf("2026-11-22") }
    var quantity by remember { mutableIntStateOf(1) }

    val categories = listOf("Semua", "Audio & Visual", "Elektronik & Jaringan", "Multimedia & Kamera", "Hardware & Lab")
    val filteredItems = items.filter { item ->
        (selectedCategory == "Semua" || item.category == selectedCategory) &&
        (searchQuery.isBlank() || item.name.contains(searchQuery, ignoreCase = true) || item.description.contains(searchQuery, ignoreCase = true))
    }

    Scaffold(
        containerColor = BgMain,
        topBar = {
            TopAppBar(
                title = {
                    Column {
                        Text(
                            text = "INVENTRA",
                            fontSize = 18.sp,
                            fontWeight = FontWeight.Black,
                            letterSpacing = 1.sp,
                            color = DeepBlack
                        )
                        Text(
                            text = if (currentUser.role == UserRole.ADMIN) "Administrator Lab MI" else "${currentUser.name} • ${currentUser.unitName}",
                            fontSize = 11.sp,
                            fontWeight = FontWeight.SemiBold,
                            color = TextGray
                        )
                    }
                },
                actions = {
                    // Badge Peran
                    Surface(
                        shape = RoundedCornerShape(20.dp),
                        color = if (currentUser.role == UserRole.ADMIN) DeepBlack else LimeGreen,
                        modifier = Modifier.padding(end = 12.dp)
                    ) {
                        Text(
                            text = currentUser.role.badge,
                            fontSize = 10.sp,
                            fontWeight = FontWeight.Black,
                            color = if (currentUser.role == UserRole.ADMIN) LimeGreen else DeepBlack,
                            modifier = Modifier.padding(horizontal = 10.dp, vertical = 5.dp)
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
            // Search Bar ala Desain Gambar (Pill Shape dengan Icon Tune/Filter)
            item {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    OutlinedTextField(
                        value = searchQuery,
                        onValueChange = { searchQuery = it },
                        modifier = Modifier.weight(1f),
                        placeholder = { Text("Mau pinjam alat apa hari ini?", fontSize = 13.sp, color = TextGray) },
                        leadingIcon = { Icon(Icons.Default.Search, contentDescription = null, tint = DeepBlack) },
                        trailingIcon = {
                            if (searchQuery.isNotEmpty()) {
                                IconButton(onClick = { searchQuery = "" }) {
                                    Icon(Icons.Default.Clear, contentDescription = null, tint = TextGray)
                                }
                            }
                        },
                        shape = RoundedCornerShape(26.dp),
                        colors = OutlinedTextFieldDefaults.colors(
                            focusedContainerColor = SurfaceWhite,
                            unfocusedContainerColor = SurfaceWhite,
                            focusedBorderColor = DeepBlack,
                            unfocusedBorderColor = BorderSubtle
                        ),
                        singleLine = true
                    )

                    // Tombol Tune/Filter Kanan
                    Surface(
                        shape = CircleShape,
                        color = SurfaceWhite,
                        border = BorderStroke(1.dp, BorderSubtle),
                        modifier = Modifier
                            .size(52.dp)
                            .clip(CircleShape)
                            .clickable { onNavigateToCatalog() }
                    ) {
                        Box(contentAlignment = Alignment.Center) {
                            Icon(Icons.Default.Tune, contentDescription = "Filter", tint = DeepBlack, modifier = Modifier.size(20.dp))
                        }
                    }
                }
            }

            // PROMO / ANNOUNCEMENT BANNER (Sesuai Banner Hijau Kekuningan di Gambar Kiri)
            item {
                Card(
                    modifier = Modifier.fillMaxWidth(),
                    shape = RoundedCornerShape(24.dp),
                    colors = CardDefaults.cardColors(containerColor = LimeGreen),
                    elevation = CardDefaults.cardElevation(defaultElevation = 0.dp)
                ) {
                    Column(
                        modifier = Modifier.padding(20.dp)
                    ) {
                        // Badge Hitam Kecil di Atas
                        Surface(
                            shape = RoundedCornerShape(12.dp),
                            color = DeepBlack
                        ) {
                            Text(
                                text = "ASET RESMI LAB MANAJEMEN INFORMATIKA",
                                fontSize = 9.5.sp,
                                fontWeight = FontWeight.Black,
                                letterSpacing = 0.5.sp,
                                color = LimeGreen,
                                modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp)
                            )
                        }

                        Spacer(modifier = Modifier.height(10.dp))

                        Text(
                            text = "Peminjaman Alat Kampus Terbuka Lintas Program Studi",
                            fontSize = 18.sp,
                            fontWeight = FontWeight.Black,
                            lineHeight = 23.sp,
                            color = DeepBlack
                        )

                        Spacer(modifier = Modifier.height(6.dp))

                        Text(
                            text = "Mahasiswa prodi TRI, TRPL, Akuntansi & lainnya dapat meminjam proyektor, switch, kamera, dan alat lab MI.",
                            fontSize = 11.5.sp,
                            color = CharcoalGray,
                            lineHeight = 16.sp
                        )

                        Spacer(modifier = Modifier.height(16.dp))

                        // Tombol Pinjam Sekarang (Pill Hitam dengan Panah)
                        Surface(
                            shape = RoundedCornerShape(22.dp),
                            color = DeepBlack,
                            modifier = Modifier
                                .clip(RoundedCornerShape(22.dp))
                                .clickable { onNavigateToCatalog() }
                        ) {
                            Row(
                                modifier = Modifier.padding(horizontal = 16.dp, vertical = 9.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Text(
                                    text = "Lihat Semua Alat",
                                    fontSize = 12.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = SurfaceWhite
                                )
                                Spacer(modifier = Modifier.width(6.dp))
                                Icon(
                                    Icons.AutoMirrored.Filled.ArrowForward,
                                    contentDescription = null,
                                    tint = LimeGreen,
                                    modifier = Modifier.size(14.dp)
                                )
                            }
                        }
                    }
                }
            }

            // Quick Metrics (Khusus Admin MI bisa klik untuk Approval)
            item {
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    MetricCard(
                        title = "Total Alat Lab",
                        value = "${stats.totalItems}",
                        icon = Icons.Default.Inventory2,
                        modifier = Modifier.weight(1f),
                        onClick = onNavigateToCatalog
                    )
                    MetricCard(
                        title = if (currentUser.role == UserRole.ADMIN) "Menunggu Approval" else "Antrean Pinjam",
                        value = "${stats.pendingLoans}",
                        icon = Icons.Default.HourglassTop,
                        isHighlighted = currentUser.role == UserRole.ADMIN && stats.pendingLoans > 0,
                        modifier = Modifier.weight(1f),
                        onClick = { if (currentUser.role == UserRole.ADMIN) onNavigateToAdmin() }
                    )
                }
            }

            // Header Kategori
            item {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = "Kategori Alat",
                        fontSize = 16.sp,
                        fontWeight = FontWeight.Black,
                        color = DeepBlack
                    )
                    Text(
                        text = "Lihat Semua",
                        fontSize = 12.sp,
                        fontWeight = FontWeight.Bold,
                        color = TextGray,
                        modifier = Modifier.clickable { onNavigateToCatalog() }
                    )
                }
            }

            // Categories Filter Bar (Pills)
            item {
                LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    items(categories) { cat ->
                        val isSelected = selectedCategory == cat
                        Surface(
                            shape = RoundedCornerShape(20.dp),
                            color = if (isSelected) DeepBlack else SurfaceWhite,
                            border = BorderStroke(1.dp, if (isSelected) DeepBlack else BorderSubtle),
                            modifier = Modifier
                                .clip(RoundedCornerShape(20.dp))
                                .clickable { selectedCategory = cat }
                        ) {
                            Text(
                                text = cat,
                                fontSize = 12.sp,
                                fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Medium,
                                color = if (isSelected) LimeGreen else DeepBlack,
                                modifier = Modifier.padding(horizontal = 14.dp, vertical = 8.dp)
                            )
                        }
                    }
                }
            }

            // Items List
            items(filteredItems) { item ->
                InventoryCard(
                    item = item,
                    onBorrowClick = {
                        borrowingItem = item
                        purpose = "Praktikum & Uji Kompetensi Mahasiswa (${currentUser.unitName})"
                        quantity = 1
                    }
                )
            }
        }
    }

    // MODAL DETAIL / FORM PINJAM (Mengikuti Gaya "Details" pada Gambar Kanan)
    if (borrowingItem != null) {
        val target = borrowingItem!!
        AlertDialog(
            onDismissRequest = { borrowingItem = null },
            shape = RoundedCornerShape(24.dp),
            containerColor = SurfaceWhite,
            title = {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = "Detail Peminjaman",
                        fontSize = 17.sp,
                        fontWeight = FontWeight.Black,
                        color = DeepBlack
                    )
                    IconButton(onClick = { borrowingItem = null }, modifier = Modifier.size(24.dp)) {
                        Icon(Icons.Default.Close, contentDescription = "Tutup", tint = TextGray)
                    }
                }
            },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    // Foto Barang jika ada
                    if (target.imageUrl.isNotBlank()) {
                        Box(
                            modifier = Modifier
                                .fillMaxWidth()
                                .height(130.dp)
                                .clip(RoundedCornerShape(14.dp))
                                .background(SurfaceMuted)
                        ) {
                            coil.compose.AsyncImage(
                                model = target.imageUrl,
                                contentDescription = target.name,
                                modifier = Modifier.fillMaxSize(),
                                contentScale = androidx.compose.ui.layout.ContentScale.Crop
                            )
                        }
                    }

                    // Nama Alat
                    Text(
                        text = target.name,
                        fontSize = 16.sp,
                        fontWeight = FontWeight.Bold,
                        color = DeepBlack
                    )

                    // Info Pemilik Lab MI & Lokasi
                    Surface(
                        shape = RoundedCornerShape(14.dp),
                        color = SurfaceMuted,
                        modifier = Modifier.fillMaxWidth()
                    ) {
                        Column(modifier = Modifier.padding(10.dp)) {
                            Text(
                                text = "Pengelola: ${target.ownerName}",
                                fontSize = 11.5.sp,
                                fontWeight = FontWeight.Bold,
                                color = DeepBlack
                            )
                            Text(
                                text = "Lokasi: ${target.location}",
                                fontSize = 11.sp,
                                color = TextGray
                            )
                            Text(
                                text = "Peminjam: ${currentUser.name} (${currentUser.unitName})",
                                fontSize = 11.sp,
                                color = TextGray
                            )
                        }
                    }

                    // Selector Jumlah Unit (ala "- 1 +" pada gambar kanan)
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = "Jumlah Unit:",
                            fontSize = 12.5.sp,
                            fontWeight = FontWeight.Bold,
                            color = DeepBlack
                        )
                        Surface(
                            shape = RoundedCornerShape(16.dp),
                            color = SurfaceMuted,
                            border = BorderStroke(1.dp, BorderSubtle)
                        ) {
                            Row(
                                verticalAlignment = Alignment.CenterVertically,
                                modifier = Modifier.padding(horizontal = 8.dp, vertical = 4.dp)
                            ) {
                                IconButton(
                                    onClick = { if (quantity > 1) quantity-- },
                                    modifier = Modifier.size(26.dp)
                                ) {
                                    Icon(Icons.Default.Remove, contentDescription = null, modifier = Modifier.size(14.dp))
                                }
                                Text(
                                    text = "$quantity",
                                    fontWeight = FontWeight.Black,
                                    fontSize = 13.sp,
                                    modifier = Modifier.padding(horizontal = 8.dp)
                                )
                                IconButton(
                                    onClick = { if (quantity < target.availableStock) quantity++ },
                                    modifier = Modifier.size(26.dp)
                                ) {
                                    Icon(Icons.Default.Add, contentDescription = null, modifier = Modifier.size(14.dp))
                                }
                            }
                        }
                    }

                    OutlinedTextField(
                        value = purpose,
                        onValueChange = { purpose = it },
                        label = { Text("Keperluan Peminjaman") },
                        modifier = Modifier.fillMaxWidth(),
                        shape = RoundedCornerShape(12.dp)
                    )

                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        OutlinedTextField(
                            value = startDate,
                            onValueChange = { startDate = it },
                            label = { Text("Tgl Mulai") },
                            modifier = Modifier.weight(1f),
                            shape = RoundedCornerShape(12.dp)
                        )
                        OutlinedTextField(
                            value = endDate,
                            onValueChange = { endDate = it },
                            label = { Text("Tgl Selesai") },
                            modifier = Modifier.weight(1f),
                            shape = RoundedCornerShape(12.dp)
                        )
                    }

                    // Info Biaya Pinjam
                    if (target.rentalPricePerDay > 0) {
                        val estCost = target.rentalPricePerDay * quantity
                        Surface(
                            shape = RoundedCornerShape(12.dp),
                            color = LimeGreenBg,
                            modifier = Modifier.fillMaxWidth()
                        ) {
                            Row(
                                modifier = Modifier.padding(10.dp),
                                horizontalArrangement = Arrangement.SpaceBetween,
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Text(text = "Total Biaya Pinjam:", fontSize = 12.sp, fontWeight = FontWeight.Bold, color = DeepBlack)
                                Text(text = "Rp ${String.format("%,.0f", estCost)} (Bisa Tunai / QRIS)", fontSize = 12.sp, fontWeight = FontWeight.Black, color = DeepBlack)
                            }
                        }
                    }

                    Text(
                        text = "Aturan Lab MI:\n${target.borrowRules}",
                        fontSize = 11.sp,
                        color = TextGray,
                        lineHeight = 15.sp
                    )
                }
            },
            confirmButton = {
                // Tombol Hijau Kekuningan Lebar (ala tombol "Add to Cart" di gambar kanan)
                LimePillButton(
                    text = "Ajukan Peminjaman ke Lab MI",
                    onClick = {
                        onBorrowItem(target, purpose, startDate, endDate, quantity)
                        borrowingItem = null
                    },
                    modifier = Modifier.fillMaxWidth(),
                    icon = Icons.Default.Send
                )
            },
            dismissButton = null
        )
    }
}

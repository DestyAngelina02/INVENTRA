package com.polinela.inventra.ui.screens

import android.net.Uri
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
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
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import coil.compose.AsyncImage
import com.polinela.inventra.data.model.InventoryItem
import com.polinela.inventra.data.model.User
import com.polinela.inventra.data.model.UserRole
import com.polinela.inventra.ui.components.BlackPillButton
import com.polinela.inventra.ui.components.InventoryCard
import com.polinela.inventra.ui.components.LimePillButton
import com.polinela.inventra.ui.theme.*

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun CatalogScreen(
    currentUser: User,
    items: List<InventoryItem>,
    onBorrowItem: (InventoryItem) -> Unit,
    onAddItem: (InventoryItem) -> Unit,
    onEditItem: (InventoryItem) -> Unit,
    onDeleteItem: (String) -> Unit
) {
    var searchQuery by remember { mutableStateOf("") }
    var selectedCategory by remember { mutableStateOf("Semua") }

    // Dialog States
    var showAddDialog by remember { mutableStateOf(false) }
    var editingItem by remember { mutableStateOf<InventoryItem?>(null) }
    var deletingItem by remember { mutableStateOf<InventoryItem?>(null) }

    // Form Fields (untuk Tambah / Edit)
    var formName by remember { mutableStateOf("") }
    var formCategory by remember { mutableStateOf("Elektronik & Jaringan") }
    var formDesc by remember { mutableStateOf("") }
    var formLocation by remember { mutableStateOf("Gedung TI Lt. 2 - Lab MI") }
    var formStock by remember { mutableStateOf("3") }
    var formPrice by remember { mutableStateOf("0") }
    var formImageUrl by remember { mutableStateOf("") }

    val categories = listOf("Semua", "Audio & Visual", "Elektronik & Jaringan", "Multimedia & Kamera", "Hardware & Lab")
    val filtered = items.filter { item ->
        (selectedCategory == "Semua" || item.category == selectedCategory) &&
        (searchQuery.isBlank() || item.name.contains(searchQuery, ignoreCase = true) || item.description.contains(searchQuery, ignoreCase = true))
    }

    // Photo Picker dari Galeri HP Android
    val photoPickerLauncher = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.GetContent()
    ) { uri: Uri? ->
        uri?.let {
            formImageUrl = it.toString()
        }
    }

    Scaffold(
        containerColor = BgMain,
        topBar = {
            TopAppBar(
                title = {
                    Column {
                        Text(
                            text = "Katalog Alat Lab MI",
                            fontSize = 18.sp,
                            fontWeight = FontWeight.Black,
                            color = DeepBlack
                        )
                        Text(
                            text = if (currentUser.role == UserRole.ADMIN) "Mode Pengelola (Bisa Tambah, Edit & Hapus)" else "Peminjaman Terbuka Lintas Prodi",
                            fontSize = 11.5.sp,
                            color = TextGray
                        )
                    }
                },
                actions = {
                    if (currentUser.role == UserRole.ADMIN) {
                        IconButton(
                            onClick = {
                                formName = ""
                                formCategory = "Elektronik & Jaringan"
                                formDesc = ""
                                formLocation = "Gedung TI Lt. 2 - Lab MI"
                                formStock = "3"
                                formPrice = "0"
                                formImageUrl = "https://images.unsplash.com/photo-1544197150-b99a580bb7a8?w=600"
                                showAddDialog = true
                            }
                        ) {
                            Icon(Icons.Default.AddCircle, contentDescription = "Tambah Alat Lab", tint = DeepBlack, modifier = Modifier.size(28.dp))
                        }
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
            verticalArrangement = Arrangement.spacedBy(14.dp)
        ) {
            // Search Bar
            item {
                OutlinedTextField(
                    value = searchQuery,
                    onValueChange = { searchQuery = it },
                    modifier = Modifier.fillMaxWidth(),
                    placeholder = { Text("Filter alat berdasarkan nama...", fontSize = 13.sp, color = TextGray) },
                    leadingIcon = { Icon(Icons.Default.Search, contentDescription = null, tint = DeepBlack) },
                    trailingIcon = {
                        if (searchQuery.isNotEmpty()) {
                            IconButton(onClick = { searchQuery = "" }) {
                                Icon(Icons.Default.Clear, contentDescription = null, tint = TextGray)
                            }
                        }
                    },
                    shape = RoundedCornerShape(24.dp),
                    colors = OutlinedTextFieldDefaults.colors(
                        focusedContainerColor = SurfaceWhite,
                        unfocusedContainerColor = SurfaceWhite,
                        focusedBorderColor = DeepBlack,
                        unfocusedBorderColor = BorderSubtle
                    ),
                    singleLine = true
                )
            }

            // Categories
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

            // Items
            items(filtered) { item ->
                InventoryCard(
                    item = item,
                    isAdmin = currentUser.role == UserRole.ADMIN,
                    onBorrowClick = { onBorrowItem(item) },
                    onEditClick = {
                        editingItem = item
                        formName = item.name
                        formCategory = item.category
                        formDesc = item.description
                        formLocation = item.location
                        formStock = item.totalStock.toString()
                        formPrice = item.rentalPricePerDay.toInt().toString()
                        formImageUrl = item.imageUrl
                    },
                    onDeleteClick = {
                        deletingItem = item
                    }
                )
            }
        }
    }

    // DIALOG TAMBAH BARANG BARU (KHUSUS ADMIN)
    if (showAddDialog) {
        AlertDialog(
            onDismissRequest = { showAddDialog = false },
            shape = RoundedCornerShape(24.dp),
            containerColor = SurfaceWhite,
            title = { Text("Tambah Aset Baru ke Lab MI", fontWeight = FontWeight.Black, fontSize = 17.sp, color = DeepBlack) },
            text = {
                LazyColumn(
                    verticalArrangement = Arrangement.spacedBy(10.dp),
                    modifier = Modifier.fillMaxWidth().heightIn(max = 420.dp)
                ) {
                    item {
                        OutlinedTextField(
                            value = formName,
                            onValueChange = { formName = it },
                            label = { Text("Nama Barang") },
                            modifier = Modifier.fillMaxWidth(),
                            shape = RoundedCornerShape(12.dp)
                        )
                    }

                    item {
                        OutlinedTextField(
                            value = formCategory,
                            onValueChange = { formCategory = it },
                            label = { Text("Kategori Alat") },
                            modifier = Modifier.fillMaxWidth(),
                            shape = RoundedCornerShape(12.dp)
                        )
                    }

                    item {
                        OutlinedTextField(
                            value = formDesc,
                            onValueChange = { formDesc = it },
                            label = { Text("Deskripsi & Spesifikasi") },
                            modifier = Modifier.fillMaxWidth(),
                            shape = RoundedCornerShape(12.dp)
                        )
                    }

                    item {
                        OutlinedTextField(
                            value = formLocation,
                            onValueChange = { formLocation = it },
                            label = { Text("Lokasi Lab MI") },
                            modifier = Modifier.fillMaxWidth(),
                            shape = RoundedCornerShape(12.dp)
                        )
                    }

                    item {
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            OutlinedTextField(
                                value = formStock,
                                onValueChange = { formStock = it },
                                label = { Text("Total Stok") },
                                modifier = Modifier.weight(1f),
                                shape = RoundedCornerShape(12.dp)
                            )
                            OutlinedTextField(
                                value = formPrice,
                                onValueChange = { formPrice = it },
                                label = { Text("Biaya (Rp/hari)") },
                                placeholder = { Text("0 = Gratis") },
                                modifier = Modifier.weight(1f),
                                shape = RoundedCornerShape(12.dp)
                            )
                        }
                    }

                    // Upload Gambar / Pilih Foto
                    item {
                        Text(text = "Foto Barang:", fontSize = 12.sp, fontWeight = FontWeight.Bold, color = DeepBlack)
                        Spacer(modifier = Modifier.height(4.dp))
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(8.dp)
                        ) {
                            Button(
                                onClick = { photoPickerLauncher.launch("image/*") },
                                shape = RoundedCornerShape(14.dp),
                                colors = ButtonDefaults.buttonColors(containerColor = DeepBlack, contentColor = SurfaceWhite)
                            ) {
                                Icon(Icons.Default.PhotoCamera, contentDescription = null, modifier = Modifier.size(16.dp))
                                Spacer(modifier = Modifier.width(6.dp))
                                Text(text = "Pilih dari Galeri", fontSize = 12.sp)
                            }
                        }
                        if (formImageUrl.isNotBlank()) {
                            Spacer(modifier = Modifier.height(8.dp))
                            Box(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .height(100.dp)
                                    .clip(RoundedCornerShape(12.dp))
                                    .background(SurfaceMuted)
                            ) {
                                AsyncImage(
                                    model = formImageUrl,
                                    contentDescription = null,
                                    modifier = Modifier.fillMaxSize(),
                                    contentScale = ContentScale.Crop
                                )
                            }
                        }
                    }
                }
            },
            confirmButton = {
                LimePillButton(
                    text = "Simpan ke Lab MI",
                    onClick = {
                        val stockInt = formStock.toIntOrNull() ?: 1
                        val priceDouble = formPrice.toDoubleOrNull() ?: 0.0
                        val newItem = InventoryItem(
                            id = "item_${System.currentTimeMillis()}",
                            name = formName,
                            category = formCategory,
                            description = formDesc,
                            ownerName = "Lab Manajemen Informatika",
                            ownerDepartment = "Teknologi Informasi",
                            ownerType = "prodi",
                            totalStock = stockInt,
                            availableStock = stockInt,
                            condition = "Sangat Baik",
                            location = formLocation,
                            borrowRules = "1. Wajib titip KTM asli peminjam.\n2. Rawat dan kembalikan tepat waktu.",
                            imageUrl = if (formImageUrl.isNotBlank()) formImageUrl else "https://images.unsplash.com/photo-1518770660439-4636190af475?w=600",
                            rentalPricePerDay = priceDouble
                        )
                        onAddItem(newItem)
                        showAddDialog = false
                    }
                )
            },
            dismissButton = {
                TextButton(onClick = { showAddDialog = false }) { Text("Batal", color = TextGray) }
            }
        )
    }

    // DIALOG EDIT BARANG (KHUSUS ADMIN)
    if (editingItem != null) {
        val target = editingItem!!
        AlertDialog(
            onDismissRequest = { editingItem = null },
            shape = RoundedCornerShape(24.dp),
            containerColor = SurfaceWhite,
            title = { Text("Edit Aset Lab MI", fontWeight = FontWeight.Black, fontSize = 17.sp, color = DeepBlack) },
            text = {
                LazyColumn(
                    verticalArrangement = Arrangement.spacedBy(10.dp),
                    modifier = Modifier.fillMaxWidth().heightIn(max = 420.dp)
                ) {
                    item {
                        OutlinedTextField(
                            value = formName,
                            onValueChange = { formName = it },
                            label = { Text("Nama Barang") },
                            modifier = Modifier.fillMaxWidth(),
                            shape = RoundedCornerShape(12.dp)
                        )
                    }

                    item {
                        OutlinedTextField(
                            value = formCategory,
                            onValueChange = { formCategory = it },
                            label = { Text("Kategori Alat") },
                            modifier = Modifier.fillMaxWidth(),
                            shape = RoundedCornerShape(12.dp)
                        )
                    }

                    item {
                        OutlinedTextField(
                            value = formDesc,
                            onValueChange = { formDesc = it },
                            label = { Text("Deskripsi & Spesifikasi") },
                            modifier = Modifier.fillMaxWidth(),
                            shape = RoundedCornerShape(12.dp)
                        )
                    }

                    item {
                        OutlinedTextField(
                            value = formLocation,
                            onValueChange = { formLocation = it },
                            label = { Text("Lokasi Lab MI") },
                            modifier = Modifier.fillMaxWidth(),
                            shape = RoundedCornerShape(12.dp)
                        )
                    }

                    item {
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            OutlinedTextField(
                                value = formStock,
                                onValueChange = { formStock = it },
                                label = { Text("Total Stok") },
                                modifier = Modifier.weight(1f),
                                shape = RoundedCornerShape(12.dp)
                            )
                            OutlinedTextField(
                                value = formPrice,
                                onValueChange = { formPrice = it },
                                label = { Text("Biaya (Rp/hari)") },
                                placeholder = { Text("0 = Gratis") },
                                modifier = Modifier.weight(1f),
                                shape = RoundedCornerShape(12.dp)
                            )
                        }
                    }

                    item {
                        Text(text = "Foto Barang:", fontSize = 12.sp, fontWeight = FontWeight.Bold, color = DeepBlack)
                        Spacer(modifier = Modifier.height(4.dp))
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(8.dp)
                        ) {
                            Button(
                                onClick = { photoPickerLauncher.launch("image/*") },
                                shape = RoundedCornerShape(14.dp),
                                colors = ButtonDefaults.buttonColors(containerColor = DeepBlack, contentColor = SurfaceWhite)
                            ) {
                                Icon(Icons.Default.PhotoCamera, contentDescription = null, modifier = Modifier.size(16.dp))
                                Spacer(modifier = Modifier.width(6.dp))
                                Text(text = "Ganti Foto dari Galeri", fontSize = 12.sp)
                            }
                        }
                        if (formImageUrl.isNotBlank()) {
                            Spacer(modifier = Modifier.height(8.dp))
                            Box(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .height(100.dp)
                                    .clip(RoundedCornerShape(12.dp))
                                    .background(SurfaceMuted)
                            ) {
                                AsyncImage(
                                    model = formImageUrl,
                                    contentDescription = null,
                                    modifier = Modifier.fillMaxSize(),
                                    contentScale = ContentScale.Crop
                                )
                            }
                        }
                    }
                }
            },
            confirmButton = {
                LimePillButton(
                    text = "Perbarui Barang",
                    onClick = {
                        val stockInt = formStock.toIntOrNull() ?: target.totalStock
                        val priceDouble = formPrice.toDoubleOrNull() ?: target.rentalPricePerDay
                        val updatedItem = target.copy(
                            name = formName,
                            category = formCategory,
                            description = formDesc,
                            location = formLocation,
                            totalStock = stockInt,
                            availableStock = minOf(stockInt, target.availableStock),
                            rentalPricePerDay = priceDouble,
                            imageUrl = formImageUrl
                        )
                        onEditItem(updatedItem)
                        editingItem = null
                    }
                )
            },
            dismissButton = {
                TextButton(onClick = { editingItem = null }) { Text("Batal", color = TextGray) }
            }
        )
    }

    // DIALOG HAPUS BARANG (KHUSUS ADMIN)
    if (deletingItem != null) {
        val target = deletingItem!!
        AlertDialog(
            onDismissRequest = { deletingItem = null },
            shape = RoundedCornerShape(24.dp),
            containerColor = SurfaceWhite,
            title = { Text("Hapus Aset Lab MI", fontWeight = FontWeight.Bold, fontSize = 16.sp, color = StatusRed) },
            text = {
                Text(
                    text = "Apakah kamu yakin ingin menghapus '${target.name}' dari inventaris Lab Manajemen Informatika?",
                    fontSize = 13.sp,
                    color = DeepBlack
                )
            },
            confirmButton = {
                Button(
                    onClick = {
                        onDeleteItem(target.id)
                        deletingItem = null
                    },
                    shape = RoundedCornerShape(20.dp),
                    colors = ButtonDefaults.buttonColors(containerColor = StatusRed, contentColor = SurfaceWhite)
                ) {
                    Text("Hapus Permanen", fontWeight = FontWeight.Bold)
                }
            },
            dismissButton = {
                TextButton(onClick = { deletingItem = null }) { Text("Batal", color = TextGray) }
            }
        )
    }
}

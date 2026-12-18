package com.polinela.inventra

import android.os.Bundle
import android.widget.Toast
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.animation.*
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ReceiptLong
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.navigation.compose.*
import com.polinela.inventra.data.model.*
import com.polinela.inventra.ui.screens.*
import com.polinela.inventra.ui.theme.*
import kotlinx.coroutines.launch

class MainActivity : ComponentActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val app = application as InventraApplication
        val repository = app.repository

        setContent {
            InventraTheme {
                val navController = rememberNavController()
                val coroutineScope = rememberCoroutineScope()

                // State Global
                var allUsers by remember { mutableStateOf<List<User>>(emptyList()) }
                var currentUser by remember { mutableStateOf<User?>(null) }
                var items by remember { mutableStateOf<List<InventoryItem>>(emptyList()) }
                var loans by remember { mutableStateOf<List<Loan>>(emptyList()) }
                var stats by remember { mutableStateOf(SystemStats(0, 0, 0, 0, 0)) }

                fun refreshData() {
                    coroutineScope.launch {
                        allUsers = repository.getAllUsers()
                        items = repository.getAllItems()
                        loans = repository.getAllLoans()
                        stats = repository.getSystemStats()
                    }
                }

                LaunchedEffect(Unit) {
                    refreshData()
                }

                val navBackStackEntry by navController.currentBackStackEntryAsState()
                val currentRoute = navBackStackEntry?.destination?.route

                Scaffold(
                    containerColor = BgMain,
                    bottomBar = {
                        val bottomRoutes = listOf("home", "catalog", "history", "admin", "profile")
                        if (currentRoute in bottomRoutes && currentUser != null) {
                            val user = currentUser!!
                            // Floating Bottom Navigation Bar Sesuai Desain Modern Referensi
                            Box(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .padding(horizontal = 20.dp, vertical = 12.dp)
                            ) {
                                Surface(
                                    shape = RoundedCornerShape(32.dp),
                                    color = SurfaceWhite,
                                    border = BorderStroke(1.dp, BorderSubtle),
                                    shadowElevation = 8.dp,
                                    modifier = Modifier.fillMaxWidth()
                                ) {
                                    Row(
                                        modifier = Modifier
                                            .fillMaxWidth()
                                            .padding(horizontal = 8.dp, vertical = 8.dp),
                                        horizontalArrangement = Arrangement.SpaceAround,
                                        verticalAlignment = Alignment.CenterVertically
                                    ) {
                                        if (user.role == UserRole.MAHASISWA) {
                                            // Mahasiswa Tabs: Beranda, Katalog, Riwayat, Profil
                                            NavPillItem(
                                                selected = currentRoute == "home",
                                                icon = Icons.Default.Home,
                                                label = "Home",
                                                onClick = { navController.navigate("home") { popUpTo("home") { inclusive = true } } }
                                            )
                                            NavPillItem(
                                                selected = currentRoute == "catalog",
                                                icon = Icons.Default.Category,
                                                label = "Katalog",
                                                onClick = { navController.navigate("catalog") { launchSingleTop = true } }
                                            )
                                            NavPillItem(
                                                selected = currentRoute == "history",
                                                icon = Icons.AutoMirrored.Filled.ReceiptLong,
                                                label = "Riwayat",
                                                onClick = { navController.navigate("history") { launchSingleTop = true } }
                                            )
                                            NavPillItem(
                                                selected = currentRoute == "profile",
                                                icon = Icons.Default.Person,
                                                label = "Profil",
                                                onClick = { navController.navigate("profile") { launchSingleTop = true } }
                                            )
                                        } else {
                                            // Admin Lab MI Tabs: Approval, Katalog Lab, Semua Riwayat, Profil
                                            NavPillItem(
                                                selected = currentRoute == "admin",
                                                icon = Icons.Default.AdminPanelSettings,
                                                label = "Approval",
                                                onClick = { navController.navigate("admin") { popUpTo("admin") { inclusive = true } } }
                                            )
                                            NavPillItem(
                                                selected = currentRoute == "catalog",
                                                icon = Icons.Default.Category,
                                                label = "Alat MI",
                                                onClick = { navController.navigate("catalog") { launchSingleTop = true } }
                                            )
                                            NavPillItem(
                                                selected = currentRoute == "history",
                                                icon = Icons.AutoMirrored.Filled.ReceiptLong,
                                                label = "Riwayat",
                                                onClick = { navController.navigate("history") { launchSingleTop = true } }
                                            )
                                            NavPillItem(
                                                selected = currentRoute == "profile",
                                                icon = Icons.Default.Person,
                                                label = "Profil",
                                                onClick = { navController.navigate("profile") { launchSingleTop = true } }
                                            )
                                        }
                                    }
                                }
                            }
                        }
                    }
                ) { innerPadding ->
                    NavHost(
                        navController = navController,
                        startDestination = "splash",
                        modifier = Modifier.padding(innerPadding)
                    ) {
                        // 1. Splash Screen
                        composable("splash") {
                            SplashScreen(
                                onNavigateToNext = {
                                    navController.navigate("login") {
                                        popUpTo("splash") { inclusive = true }
                                    }
                                }
                            )
                        }

                        // 2. Login & Register Screen (Pemisahan Admin MI vs Mahasiswa Lintas Prodi)
                        composable("login") {
                            LoginScreen(
                                onLoginSuccess = { user ->
                                    currentUser = user
                                    val destination = if (user.role == UserRole.ADMIN) "admin" else "home"
                                    navController.navigate(destination) {
                                        popUpTo("login") { inclusive = true }
                                    }
                                },
                                onPerformLogin = { input, pass, role ->
                                    repository.login(input, pass, role)
                                },
                                onRegisterMahasiswa = { name, nim, email, prodi, jurusan, phone ->
                                    val newUser = repository.registerMahasiswa(name, nim, email, prodi, jurusan, phone)
                                    refreshData()
                                    newUser
                                }
                            )
                        }

                        // 3. Home Screen (Mahasiswa Peminjam)
                        composable("home") {
                            val user = currentUser
                            if (user != null) {
                                HomeScreen(
                                    currentUser = user,
                                    stats = stats,
                                    items = items,
                                    onBorrowItem = { item, purpose, start, end, qty ->
                                        coroutineScope.launch {
                                            val totalCost = item.rentalPricePerDay * qty
                                            val newLoan = Loan(
                                                id = "loan_${System.currentTimeMillis()}",
                                                itemId = item.id,
                                                itemName = item.name,
                                                itemCategory = item.category,
                                                itemOwnerName = "Lab Manajemen Informatika",
                                                itemLocation = item.location,
                                                borrowerId = user.id,
                                                borrowerName = user.name,
                                                borrowerIdentifier = user.identifier,
                                                borrowerDepartment = user.department,
                                                borrowerUnit = user.unitName,
                                                borrowerPhone = user.phone,
                                                quantity = qty,
                                                startDate = start,
                                                endDate = end,
                                                purpose = purpose,
                                                status = LoanStatus.MENUNGGU,
                                                totalCost = totalCost,
                                                paymentStatus = if (totalCost > 0) PaymentStatus.BELUM_DIBAYAR else PaymentStatus.GRATIS,
                                                paymentMethod = PaymentMethod.QRIS
                                            )
                                            repository.createLoan(newLoan)
                                            refreshData()
                                            Toast.makeText(this@MainActivity, "Pengajuan pinjam dikirim ke Admin Lab MI!", Toast.LENGTH_LONG).show()
                                        }
                                    },
                                    onNavigateToCatalog = { navController.navigate("catalog") },
                                    onNavigateToAdmin = { navController.navigate("admin") },
                                    onLogout = {
                                        currentUser = null
                                        navController.navigate("login") {
                                            popUpTo("home") { inclusive = true }
                                        }
                                    }
                                )
                            }
                        }

                        // 4. Catalog Screen
                        composable("catalog") {
                            val user = currentUser
                            if (user != null) {
                                CatalogScreen(
                                    currentUser = user,
                                    items = items,
                                    onBorrowItem = { item ->
                                        navController.navigate("home")
                                    },
                                    onAddItem = { newItem ->
                                        coroutineScope.launch {
                                            repository.saveItem(newItem)
                                            refreshData()
                                            Toast.makeText(this@MainActivity, "Aset berhasil ditambahkan ke Lab MI!", Toast.LENGTH_SHORT).show()
                                        }
                                    },
                                    onEditItem = { updatedItem ->
                                        coroutineScope.launch {
                                            repository.saveItem(updatedItem)
                                            refreshData()
                                            Toast.makeText(this@MainActivity, "Data aset berhasil diperbarui!", Toast.LENGTH_SHORT).show()
                                        }
                                    },
                                    onDeleteItem = { itemId ->
                                        coroutineScope.launch {
                                            repository.deleteItem(itemId)
                                            refreshData()
                                            Toast.makeText(this@MainActivity, "Aset berhasil dihapus dari Lab MI!", Toast.LENGTH_SHORT).show()
                                        }
                                    }
                                )
                            }
                        }

                        // 5. Loan History Screen
                        composable("history") {
                            val user = currentUser
                            if (user != null) {
                                LoanHistoryScreen(
                                    currentUser = user,
                                    loans = loans,
                                    onReturnItem = { loan ->
                                        coroutineScope.launch {
                                            repository.updateLoanStatus(loan.id, LoanStatus.SELESAI)
                                            refreshData()
                                            Toast.makeText(this@MainActivity, "Barang berhasil dikembalikan ke Lab MI!", Toast.LENGTH_SHORT).show()
                                        }
                                    },
                                    onConfirmPayment = { loan, method ->
                                        coroutineScope.launch {
                                            repository.updateLoanPayment(
                                                loanId = loan.id,
                                                status = PaymentStatus.SUDAH_DIBAYAR,
                                                method = method,
                                                totalCost = loan.totalCost
                                            )
                                            refreshData()
                                            val methodText = if (method == PaymentMethod.QRIS) "QRIS Polinela" else "Tunai di Lab MI"
                                            Toast.makeText(this@MainActivity, "Pembayaran berhasil ($methodText)!", Toast.LENGTH_LONG).show()
                                        }
                                    },
                                    onAdminUpdatePayment = { loan, status, method, amount ->
                                        coroutineScope.launch {
                                            repository.updateLoanPayment(
                                                loanId = loan.id,
                                                status = status,
                                                method = method,
                                                totalCost = amount
                                            )
                                            refreshData()
                                            Toast.makeText(this@MainActivity, "Informasi pembayaran diperbarui oleh Admin!", Toast.LENGTH_SHORT).show()
                                        }
                                    }
                                )
                            }
                        }

                        // 6. Admin Dashboard Screen (Khusus Admin Lab MI)
                        composable("admin") {
                            AdminDashboardScreen(
                                stats = stats,
                                pendingLoans = loans.filter { it.status == LoanStatus.MENUNGGU },
                                allUsers = allUsers,
                                onApproveLoan = { loan ->
                                    coroutineScope.launch {
                                        repository.updateLoanStatus(loan.id, LoanStatus.DISETUJUI)
                                        refreshData()
                                        Toast.makeText(this@MainActivity, "Pengajuan peminjaman dari ${loan.borrowerName} (${loan.borrowerUnit}) disetujui!", Toast.LENGTH_LONG).show()
                                    }
                                },
                                onRejectLoan = { loan, reason ->
                                    coroutineScope.launch {
                                        repository.updateLoanStatus(loan.id, LoanStatus.DITOLAK, reason)
                                        refreshData()
                                        Toast.makeText(this@MainActivity, "Pengajuan pinjam ditolak.", Toast.LENGTH_SHORT).show()
                                    }
                                },
                                onToggleUserStatus = { targetUser ->
                                    coroutineScope.launch {
                                        repository.toggleUserStatus(targetUser.id)
                                        refreshData()
                                    }
                                }
                            )
                        }

                        // 7. Profile Screen
                        composable("profile") {
                            val user = currentUser
                            if (user != null) {
                                ProfileScreen(
                                    currentUser = user,
                                    onLogout = {
                                        currentUser = null
                                        navController.navigate("login") {
                                            popUpTo(0) { inclusive = true }
                                        }
                                    },
                                    onNavigateToAbout = { navController.navigate("about") }
                                )
                            }
                        }

                        // 8. About Screen
                        composable("about") {
                            AboutScreen(onBack = { navController.popBackStack() })
                        }
                    }
                }
            }
        }
    }
}

// Komponen Navigasi Pill Hijau Kekuningan (Mirip Pill "Home" di Gambar Kiri)
@Composable
private fun NavPillItem(
    selected: Boolean,
    icon: ImageVector,
    label: String,
    onClick: () -> Unit
) {
    if (selected) {
        Surface(
            shape = RoundedCornerShape(20.dp),
            color = LimeGreen,
            modifier = Modifier
                .clip(RoundedCornerShape(20.dp))
                .clickable { onClick() }
        ) {
            Row(
                modifier = Modifier.padding(horizontal = 14.dp, vertical = 7.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Icon(icon, contentDescription = label, tint = DeepBlack, modifier = Modifier.size(18.dp))
                Spacer(modifier = Modifier.width(6.dp))
                Text(text = label, fontWeight = FontWeight.Black, fontSize = 12.sp, color = DeepBlack)
            }
        }
    } else {
        IconButton(
            onClick = onClick,
            modifier = Modifier.size(38.dp)
        ) {
            Icon(icon, contentDescription = label, tint = TextGray, modifier = Modifier.size(20.dp))
        }
    }
}

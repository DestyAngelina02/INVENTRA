package com.polinela.inventra.ui.components

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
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
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import coil.compose.AsyncImage
import com.polinela.inventra.data.model.*
import com.polinela.inventra.ui.theme.*

@Composable
fun LimePillButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
    icon: ImageVector? = null
) {
    Button(
        onClick = onClick,
        enabled = enabled,
        shape = RoundedCornerShape(24.dp),
        colors = ButtonDefaults.buttonColors(
            containerColor = LimeGreen,
            contentColor = DeepBlack,
            disabledContainerColor = SurfaceMuted,
            disabledContentColor = TextLightGray
        ),
        contentPadding = PaddingValues(horizontal = 20.dp, vertical = 12.dp),
        modifier = modifier
    ) {
        if (icon != null) {
            Icon(icon, contentDescription = null, modifier = Modifier.size(18.dp), tint = DeepBlack)
            Spacer(modifier = Modifier.width(6.dp))
        }
        Text(text = text, fontWeight = FontWeight.Black, fontSize = 13.5.sp, maxLines = 1)
    }
}

@Composable
fun BlackPillButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
    icon: ImageVector? = null
) {
    Button(
        onClick = onClick,
        enabled = enabled,
        shape = RoundedCornerShape(24.dp),
        colors = ButtonDefaults.buttonColors(
            containerColor = DeepBlack,
            contentColor = SurfaceWhite,
            disabledContainerColor = SurfaceMuted,
            disabledContentColor = TextLightGray
        ),
        contentPadding = PaddingValues(horizontal = 20.dp, vertical = 12.dp),
        modifier = modifier
    ) {
        if (icon != null) {
            Icon(icon, contentDescription = null, modifier = Modifier.size(18.dp), tint = SurfaceWhite)
            Spacer(modifier = Modifier.width(6.dp))
        }
        Text(text = text, fontWeight = FontWeight.Bold, fontSize = 13.5.sp, maxLines = 1)
    }
}

@Composable
fun MetricCard(
    title: String,
    value: String,
    icon: ImageVector,
    modifier: Modifier = Modifier,
    isHighlighted: Boolean = false,
    onClick: (() -> Unit)? = null
) {
    Card(
        modifier = modifier
            .fillMaxWidth()
            .then(if (onClick != null) Modifier.clickable { onClick() } else Modifier),
        shape = RoundedCornerShape(20.dp),
        colors = CardDefaults.cardColors(
            containerColor = if (isHighlighted) LimeGreen else SurfaceWhite
        ),
        border = BorderStroke(1.dp, if (isHighlighted) LimeGreenDark else BorderSubtle),
        elevation = CardDefaults.cardElevation(defaultElevation = 0.dp)
    ) {
        Row(
            modifier = Modifier.padding(16.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Box(
                modifier = Modifier
                    .size(44.dp)
                    .clip(CircleShape)
                    .background(if (isHighlighted) DeepBlack else LimeGreenBg),
                contentAlignment = Alignment.Center
            ) {
                Icon(
                    icon,
                    contentDescription = null,
                    tint = if (isHighlighted) LimeGreen else DeepBlack,
                    modifier = Modifier.size(22.dp)
                )
            }
            Spacer(modifier = Modifier.width(12.dp))
            Column {
                Text(
                    text = value,
                    fontSize = 20.sp,
                    fontWeight = FontWeight.Black,
                    color = DeepBlack
                )
                Text(
                    text = title,
                    fontSize = 11.5.sp,
                    fontWeight = FontWeight.Medium,
                    color = if (isHighlighted) CharcoalGray else TextGray
                )
            }
        }
    }
}

@Composable
fun StatusBadge(
    label: String,
    color: Color = DeepBlack,
    backgroundColor: Color = SurfaceMuted,
    modifier: Modifier = Modifier
) {
    Surface(
        modifier = modifier,
        shape = RoundedCornerShape(14.dp),
        color = backgroundColor,
        border = BorderStroke(0.8.dp, color.copy(alpha = 0.25f))
    ) {
        Text(
            text = label,
            fontSize = 10.5.sp,
            fontWeight = FontWeight.Bold,
            color = color,
            modifier = Modifier.padding(horizontal = 9.dp, vertical = 4.dp),
            maxLines = 1
        )
    }
}

@Composable
fun InventoryCard(
    item: InventoryItem,
    isAdmin: Boolean = false,
    onBorrowClick: () -> Unit,
    onEditClick: (() -> Unit)? = null,
    onDeleteClick: (() -> Unit)? = null,
    modifier: Modifier = Modifier
) {
    Card(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(20.dp),
        colors = CardDefaults.cardColors(containerColor = SurfaceWhite),
        border = BorderStroke(1.dp, BorderSubtle),
        elevation = CardDefaults.cardElevation(defaultElevation = 1.dp)
    ) {
        Column(modifier = Modifier.padding(16.dp)) {
            // Tampilan Foto Barang jika ada
            if (item.imageUrl.isNotBlank()) {
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(130.dp)
                        .clip(RoundedCornerShape(14.dp))
                        .background(SurfaceMuted)
                ) {
                    AsyncImage(
                        model = item.imageUrl,
                        contentDescription = item.name,
                        modifier = Modifier.fillMaxSize(),
                        contentScale = ContentScale.Crop
                    )
                }
                Spacer(modifier = Modifier.height(12.dp))
            }

            // Header: Category tag & Stock Badge
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                StatusBadge(
                    label = item.category,
                    color = DeepBlack,
                    backgroundColor = LimeGreenBg
                )
                val statusColor = when {
                    item.availableStock <= 0 -> StatusRed
                    item.availableStock <= 2 -> StatusYellow
                    else -> StatusGreen
                }
                StatusBadge(
                    label = item.statusLabel,
                    color = statusColor,
                    backgroundColor = statusColor.copy(alpha = 0.1f)
                )
            }

            Spacer(modifier = Modifier.height(10.dp))

            // Item Name & Description
            Text(
                text = item.name,
                fontSize = 16.sp,
                fontWeight = FontWeight.Bold,
                color = DeepBlack,
                maxLines = 2,
                overflow = TextOverflow.Ellipsis
            )
            Spacer(modifier = Modifier.height(4.dp))
            Text(
                text = item.description,
                fontSize = 12.sp,
                color = TextGray,
                lineHeight = 16.sp,
                maxLines = 2,
                overflow = TextOverflow.Ellipsis
            )

            // Info Biaya Pinjam / Hari
            Spacer(modifier = Modifier.height(6.dp))
            if (item.rentalPricePerDay > 0) {
                Text(
                    text = "Biaya Pinjam: Rp ${String.format("%,.0f", item.rentalPricePerDay)} / hari",
                    fontSize = 11.5.sp,
                    fontWeight = FontWeight.Bold,
                    color = DeepBlack
                )
            } else {
                Text(
                    text = "Biaya Pinjam: Gratis (Kegiatan Kampus)",
                    fontSize = 11.5.sp,
                    fontWeight = FontWeight.SemiBold,
                    color = StatusGreen
                )
            }

            Spacer(modifier = Modifier.height(12.dp))
            HorizontalDivider(color = BorderSubtle, thickness = 0.8.dp)
            Spacer(modifier = Modifier.height(12.dp))

            // Footer: Lokasi, Stok, Tombol Aksi
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Column(modifier = Modifier.weight(1f)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Icon(Icons.Default.Place, contentDescription = null, tint = TextGray, modifier = Modifier.size(13.dp))
                        Spacer(modifier = Modifier.width(4.dp))
                        Text(text = item.location, fontSize = 11.sp, color = TextGray, maxLines = 1, overflow = TextOverflow.Ellipsis)
                    }
                    Spacer(modifier = Modifier.height(2.dp))
                    Text(
                        text = "Stok: ${item.availableStock} / ${item.totalStock} Unit",
                        fontSize = 12.sp,
                        fontWeight = FontWeight.Bold,
                        color = DeepBlack
                    )
                }

                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    // Tombol Edit & Hapus Khusus Admin
                    if (isAdmin) {
                        IconButton(
                            onClick = { onEditClick?.invoke() },
                            modifier = Modifier
                                .size(36.dp)
                                .clip(CircleShape)
                                .background(SurfaceMuted)
                        ) {
                            Icon(Icons.Default.Edit, contentDescription = "Edit Barang", tint = DeepBlack, modifier = Modifier.size(17.dp))
                        }

                        IconButton(
                            onClick = { onDeleteClick?.invoke() },
                            modifier = Modifier
                                .size(36.dp)
                                .clip(CircleShape)
                                .background(StatusRed.copy(alpha = 0.1f))
                        ) {
                            Icon(Icons.Default.DeleteOutline, contentDescription = "Hapus Barang", tint = StatusRed, modifier = Modifier.size(18.dp))
                        }
                    }

                    // Tombol Pinjam (Diberi minWidth dan single line agar tidak terpotong "Pinja\nm")
                    Button(
                        onClick = onBorrowClick,
                        enabled = item.availableStock > 0,
                        shape = RoundedCornerShape(20.dp),
                        colors = ButtonDefaults.buttonColors(
                            containerColor = if (item.availableStock > 0) LimeGreen else SurfaceMuted,
                            contentColor = if (item.availableStock > 0) DeepBlack else TextLightGray
                        ),
                        contentPadding = PaddingValues(horizontal = 18.dp, vertical = 8.dp),
                        modifier = Modifier.defaultMinSize(minWidth = 78.dp)
                    ) {
                        Text(
                            text = "Pinjam",
                            fontSize = 12.sp,
                            fontWeight = FontWeight.Black,
                            maxLines = 1,
                            softWrap = false
                        )
                    }
                }
            }
        }
    }
}

@Composable
fun LoanCard(
    loan: Loan,
    isAdminView: Boolean = false,
    onApprove: (() -> Unit)? = null,
    onReject: (() -> Unit)? = null,
    onReturn: (() -> Unit)? = null,
    onPayClick: (() -> Unit)? = null,
    onEditPaymentClick: (() -> Unit)? = null,
    modifier: Modifier = Modifier
) {
    Card(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(20.dp),
        colors = CardDefaults.cardColors(containerColor = SurfaceWhite),
        border = BorderStroke(1.dp, BorderSubtle),
        elevation = CardDefaults.cardElevation(defaultElevation = 1.dp)
    ) {
        Column(modifier = Modifier.padding(16.dp)) {
            // Header: ID & Status
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = "ID: ${loan.id}",
                    fontSize = 11.sp,
                    fontWeight = FontWeight.Bold,
                    color = TextGray
                )
                val (badgeColor, badgeBg) = when (loan.status) {
                    LoanStatus.MENUNGGU -> Pair(StatusYellow, StatusYellow.copy(alpha = 0.1f))
                    LoanStatus.DISETUJUI -> Pair(StatusBlue, StatusBlue.copy(alpha = 0.1f))
                    LoanStatus.SEDANG_DIPINJAM -> Pair(StatusGreen, StatusGreen.copy(alpha = 0.1f))
                    LoanStatus.DITOLAK -> Pair(StatusRed, StatusRed.copy(alpha = 0.1f))
                    LoanStatus.SELESAI -> Pair(DeepBlack, SurfaceMuted)
                }
                StatusBadge(label = loan.status.label, color = badgeColor, backgroundColor = badgeBg)
            }

            Spacer(modifier = Modifier.height(10.dp))

            // Item Name
            Text(
                text = loan.itemName,
                fontSize = 15.sp,
                fontWeight = FontWeight.Bold,
                color = DeepBlack
            )

            Spacer(modifier = Modifier.height(6.dp))

            // Borrower Info
            Surface(
                shape = RoundedCornerShape(12.dp),
                color = SurfaceMuted,
                modifier = Modifier.fillMaxWidth()
            ) {
                Column(modifier = Modifier.padding(10.dp)) {
                    Text(
                        text = "Peminjam: ${loan.borrowerName} (${loan.borrowerIdentifier})",
                        fontSize = 12.sp,
                        fontWeight = FontWeight.SemiBold,
                        color = DeepBlack
                    )
                    Text(
                        text = "Asal Prodi: ${loan.borrowerUnit} • ${loan.borrowerDepartment}",
                        fontSize = 11.5.sp,
                        color = TextGray
                    )
                    Text(
                        text = "No. HP: ${loan.borrowerPhone}",
                        fontSize = 11.sp,
                        color = TextGray
                    )
                }
            }

            Spacer(modifier = Modifier.height(8.dp))
            Text(
                text = "Jadwal: ${loan.startDate} s/d ${loan.endDate} (${loan.quantity} unit)",
                fontSize = 12.sp,
                fontWeight = FontWeight.SemiBold,
                color = DeepBlack
            )
            Text(
                text = "Keperluan: ${loan.purpose}",
                fontSize = 11.5.sp,
                color = TextGray
            )

            // Info Biaya & Metode Pembayaran (Tunai / QRIS)
            Spacer(modifier = Modifier.height(8.dp))
            Surface(
                shape = RoundedCornerShape(12.dp),
                color = LimeGreenBg.copy(alpha = 0.7f),
                border = BorderStroke(0.8.dp, LimeGreenDark.copy(alpha = 0.3f)),
                modifier = Modifier.fillMaxWidth()
            ) {
                Row(
                    modifier = Modifier.padding(horizontal = 12.dp, vertical = 8.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column {
                        Text(
                            text = if (loan.totalCost > 0) "Total Biaya: Rp ${String.format("%,.0f", loan.totalCost)}" else "Total Biaya: Gratis",
                            fontSize = 12.sp,
                            fontWeight = FontWeight.Black,
                            color = DeepBlack
                        )
                        Text(
                            text = "Metode: ${loan.paymentMethod.label}",
                            fontSize = 11.sp,
                            color = CharcoalGray
                        )
                    }

                    Row(verticalAlignment = Alignment.CenterVertically) {
                        val payColor = when (loan.paymentStatus) {
                            PaymentStatus.SUDAH_DIBAYAR -> StatusGreen
                            PaymentStatus.BELUM_DIBAYAR -> StatusRed
                            PaymentStatus.GRATIS -> StatusBlue
                        }
                        StatusBadge(
                            label = loan.paymentStatus.label,
                            color = payColor,
                            backgroundColor = payColor.copy(alpha = 0.12f)
                        )

                        if (isAdminView && onEditPaymentClick != null) {
                            Spacer(modifier = Modifier.width(4.dp))
                            IconButton(onClick = onEditPaymentClick, modifier = Modifier.size(26.dp)) {
                                Icon(Icons.Default.Edit, contentDescription = "Ubah Pembayaran", modifier = Modifier.size(15.dp), tint = DeepBlack)
                            }
                        }
                    }
                }
            }

            // Tombol Bayar Sekarang (Jika belum dibayar & ada biaya)
            if (loan.totalCost > 0 && loan.paymentStatus == PaymentStatus.BELUM_DIBAYAR && onPayClick != null) {
                Spacer(modifier = Modifier.height(10.dp))
                Button(
                    onClick = onPayClick,
                    shape = RoundedCornerShape(20.dp),
                    colors = ButtonDefaults.buttonColors(containerColor = LimeGreen, contentColor = DeepBlack),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Icon(Icons.Default.Payment, contentDescription = null, modifier = Modifier.size(16.dp))
                    Spacer(modifier = Modifier.width(6.dp))
                    Text(text = "Bayar Sekarang (Pilih Tunai / QRIS)", fontSize = 12.sp, fontWeight = FontWeight.Black)
                }
            }

            if (loan.rejectionReason.isNotBlank()) {
                Spacer(modifier = Modifier.height(4.dp))
                Text(
                    text = "Catatan Admin: ${loan.rejectionReason}",
                    fontSize = 11.sp,
                    color = StatusRed
                )
            }

            // Actions for Admin (Approval / Rejection)
            if (isAdminView && loan.status == LoanStatus.MENUNGGU) {
                Spacer(modifier = Modifier.height(12.dp))
                HorizontalDivider(color = BorderSubtle, thickness = 0.8.dp)
                Spacer(modifier = Modifier.height(10.dp))
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.End
                ) {
                    OutlinedButton(
                        onClick = { onReject?.invoke() },
                        shape = RoundedCornerShape(20.dp),
                        colors = ButtonDefaults.outlinedButtonColors(contentColor = StatusRed),
                        border = BorderStroke(1.dp, StatusRed),
                        contentPadding = PaddingValues(horizontal = 14.dp, vertical = 6.dp)
                    ) {
                        Text(text = "Tolak", fontSize = 12.sp, fontWeight = FontWeight.Bold)
                    }
                    Spacer(modifier = Modifier.width(8.dp))
                    Button(
                        onClick = { onApprove?.invoke() },
                        shape = RoundedCornerShape(20.dp),
                        colors = ButtonDefaults.buttonColors(containerColor = LimeGreen, contentColor = DeepBlack),
                        contentPadding = PaddingValues(horizontal = 16.dp, vertical = 6.dp)
                    ) {
                        Text(text = "Setujui Pinjam", fontSize = 12.sp, fontWeight = FontWeight.Black)
                    }
                }
            } else if (onReturn != null && loan.status == LoanStatus.SEDANG_DIPINJAM) {
                Spacer(modifier = Modifier.height(12.dp))
                HorizontalDivider(color = BorderSubtle, thickness = 0.8.dp)
                Spacer(modifier = Modifier.height(10.dp))
                Button(
                    onClick = { onReturn() },
                    shape = RoundedCornerShape(20.dp),
                    colors = ButtonDefaults.buttonColors(containerColor = DeepBlack, contentColor = SurfaceWhite),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Text(text = "Konfirmasi Pengembalian ke Lab MI", fontSize = 12.sp, fontWeight = FontWeight.Bold)
                }
            }
        }
    }
}

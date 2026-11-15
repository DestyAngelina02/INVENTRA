import 'package:flutter_test/flutter_test.dart';
import 'package:inventra/services/app_state_provider.dart';
import 'package:inventra/models/loan_model.dart';
import 'package:inventra/models/user_model.dart';
import 'package:inventra/models/inventory_item.dart';

void main() {
  group('INVENTRA Polinela Loan & Inventory Workflow Test', () {
    late AppStateProvider provider;

    setUp(() {
      provider = AppStateProvider();
    });

    test('Initial user is Rian Pratama from TRI (Teknologi Rekayasa Internet)', () {
      expect(provider.currentUser?.name, 'Rian Pratama');
      expect(provider.currentUser?.unitName, 'Teknologi Rekayasa Internet');
      expect(provider.currentUser?.department, 'Teknologi Informasi');
      expect(provider.currentUser?.role, UserRole.mahasiswa);
    });

    test('Prodi Manajemen Informatika owns 5 projectors (Epson EB-X500)', () {
      final projector = provider.items.firstWhere((it) => it.id == 'item_01');
      expect(projector.name, contains('Proyektor Epson EB-X500'));
      expect(projector.ownerName, 'Manajemen Informatika');
      expect(projector.totalStock, 5);
    });

    test('TRI student can submit loan request for 1 projector', () {
      final projectorBefore = provider.items.firstWhere((it) => it.id == 'item_01');
      final initialAvailable = projectorBefore.availableStock;

      provider.createLoanRequest(
        itemId: 'item_01',
        quantity: 1,
        startDate: DateTime.now().add(const Duration(days: 1)),
        endDate: DateTime.now().add(const Duration(days: 3)),
        purpose: 'Presentasi Proyek Jaringan Nirkabel di Lab TRI',
        notes: 'Pengambilan pukul 09.00 WIB',
      );

      final myLoans = provider.myLoans;
      final newLoan = myLoans.first;

      expect(newLoan.itemName, contains('Proyektor Epson EB-X500'));
      expect(newLoan.borrowerName, 'Rian Pratama');
      expect(newLoan.borrowerUnit, 'Teknologi Rekayasa Internet');
      expect(newLoan.itemOwnerName, 'Manajemen Informatika');
      expect(newLoan.quantity, 1);
      expect(newLoan.status, LoanStatus.menungguPersetujuan);

      // Verify stock reservation
      final projectorAfter = provider.items.firstWhere((it) => it.id == 'item_01');
      expect(projectorAfter.availableStock, initialAvailable - 1);
    });

    test('Owner (Fadhil from Manajemen Informatika) can approve loan, mark borrowed, and confirm return', () {
      // 1. TRI student creates request
      provider.createLoanRequest(
        itemId: 'item_01',
        quantity: 1,
        startDate: DateTime.now().add(const Duration(days: 1)),
        endDate: DateTime.now().add(const Duration(days: 3)),
        purpose: 'Seminar Teknologi',
      );
      final createdLoanId = provider.myLoans.first.id;

      // 2. Switch to Fadhil (Prodi Manajemen Informatika - Item Owner)
      provider.switchUser('user_mi_01');
      expect(provider.currentUser?.unitName, 'Manajemen Informatika');

      // 3. Fadhil sees incoming loan request
      final incoming = provider.incomingLoanRequests;
      final loanToApprove = incoming.firstWhere((l) => l.id == createdLoanId);
      expect(loanToApprove.status, LoanStatus.menungguPersetujuan);

      // 4. Fadhil approves loan
      provider.approveLoan(loanToApprove.id);
      expect(provider.loans.firstWhere((l) => l.id == createdLoanId).status, LoanStatus.disetujui);

      // 5. Item is picked up (Sedang Dipinjam)
      provider.markAsBorrowed(loanToApprove.id);
      expect(provider.loans.firstWhere((l) => l.id == createdLoanId).status, LoanStatus.sedangDipinjam);

      // 6. Switch back to Rian (TRI) to return the projector
      provider.switchUser('user_tri_01');
      provider.requestReturn(createdLoanId, 'Proyektor dikembalikan dalam kondisi mulus & tas lengkap.');
      expect(provider.loans.firstWhere((l) => l.id == createdLoanId).status, LoanStatus.menungguKonfirmasiPengembalian);

      // 7. Fadhil (MI) inspects and confirms return
      provider.switchUser('user_mi_01');
      final stockBeforeConfirm = provider.items.firstWhere((it) => it.id == 'item_01').availableStock;
      provider.confirmReturn(createdLoanId);

      // Status becomes Selesai and stock restored!
      expect(provider.loans.firstWhere((l) => l.id == createdLoanId).status, LoanStatus.selesai);
      final stockAfterConfirm = provider.items.firstWhere((it) => it.id == 'item_01').availableStock;
      expect(stockAfterConfirm, stockBeforeConfirm + 1);
    });

    test('Admin (Dr. Hendra) can access campus-wide dashboard, verify items, and toggle user active status', () {
      provider.switchUser('user_admin_01');
      expect(provider.isAdmin, isTrue);
      expect(provider.currentUser?.role, UserRole.admin);

      // Admin sees all incoming requests
      expect(provider.incomingLoanRequests.length, provider.loans.length);

      // Admin toggles user status
      final targetUserId = 'user_tri_01';
      final statusBefore = provider.users.firstWhere((u) => u.id == targetUserId).isActive;
      provider.toggleUserStatus(targetUserId);
      final statusAfter = provider.users.firstWhere((u) => u.id == targetUserId).isActive;
      expect(statusAfter, !statusBefore);

      // Admin verifikasi inventaris
      provider.setItemVerification('item_01', false);
      expect(provider.items.firstWhere((it) => it.id == 'item_01').isVerified, isFalse);
      provider.setItemVerification('item_01', true);
      expect(provider.items.firstWhere((it) => it.id == 'item_01').isVerified, isTrue);
    });

    test('CRUD Inventory: Item can be added, updated, and deleted', () {
      final initialCount = provider.items.length;
      final newItem = InventoryItem(
        id: 'test_item_99',
        name: 'Proyektor Mini Portable Test',
        category: 'Audio & Visual',
        description: 'Deskripsi uji coba',
        ownerName: 'Teknologi Rekayasa Internet',
        ownerDepartment: 'Teknologi Informasi',
        ownerType: 'prodi',
        totalStock: 3,
        availableStock: 3,
        condition: 'Baik',
        location: 'Lab TI',
        borrowRules: 'Aturan uji coba',
        imageUrl: 'https://images.unsplash.com/test.jpg',
        rentalPricePerDay: 20000,
        createdAt: DateTime.now(),
      );

      // 1. Create
      provider.addInventoryItem(newItem);
      expect(provider.items.length, initialCount + 1);
      expect(provider.items.first.id, 'test_item_99');

      // 2. Update
      final updatedItem = newItem.copyWith(name: 'Proyektor Mini Versi 2.0', rentalPricePerDay: 25000);
      provider.updateInventoryItem(updatedItem);
      final found = provider.items.firstWhere((it) => it.id == 'test_item_99');
      expect(found.name, 'Proyektor Mini Versi 2.0');
      expect(found.rentalPricePerDay, 25000);

      // 3. Delete
      provider.deleteInventoryItem('test_item_99');
      expect(provider.items.length, initialCount);
      expect(provider.items.any((it) => it.id == 'test_item_99'), isFalse);
    });

    test('Pricing & Payment: Loan computes cost and can be paid', () {
      // Create a loan for an item with rental fee (Sound system: 25.000/day)
      provider.createLoanRequest(
        itemId: 'item_03',
        quantity: 2,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 3)),
        purpose: 'Acara Musik UKM',
      );

      final loan = provider.myLoans.first;
      expect(loan.rentalPricePerDay, 25000);
      expect(loan.quantity, 2);
      expect(loan.totalCost, 25000 * 2 * 3); // 150.000
      expect(loan.paymentStatus, PaymentStatus.menungguPembayaran);

      // Process payment
      provider.processPayment(loan.id, 'QRIS');
      final paidLoan = provider.loans.firstWhere((l) => l.id == loan.id);
      expect(paidLoan.paymentStatus, PaymentStatus.sudahDibayar);
      expect(paidLoan.paymentMethod, 'QRIS');
      expect(paidLoan.paidAt, isNotNull);
    });

    test('Cancel/Delete Loan: Borrower can cancel pending loan and restore stock', () {
      final itemBefore = provider.items.firstWhere((it) => it.id == 'item_02');
      final stockBefore = itemBefore.availableStock;

      provider.createLoanRequest(
        itemId: 'item_02',
        quantity: 1,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 2)),
        purpose: 'Uji Coba Jaringan',
      );

      final newLoan = provider.myLoans.first;
      expect(provider.items.firstWhere((it) => it.id == 'item_02').availableStock, stockBefore - 1);

      // Delete / cancel loan
      provider.deleteLoan(newLoan.id);
      expect(provider.loans.any((l) => l.id == newLoan.id), isFalse);
      // Stock should be restored
      expect(provider.items.firstWhere((it) => it.id == 'item_02').availableStock, stockBefore);
    });
  });
}


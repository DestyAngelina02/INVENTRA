import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/inventory_item.dart';
import '../models/loan_model.dart';
import 'dummy_data.dart';

class AppStateProvider extends ChangeNotifier {
  List<UserModel> _users = [];
  List<InventoryItem> _items = [];
  List<LoanModel> _loans = [];
  UserModel? _currentUser;

  AppStateProvider() {
    _initializeData();
  }

  void _initializeData() {
    _users = List.from(DummyData.initialUsers);
    _items = List.from(DummyData.initialItems);
    _loans = List.from(DummyData.initialLoans);
    // Default logged in user: Rian Pratama (TRI) to experience the borrowing flow right away
    _currentUser = _users.first;
    notifyListeners();
  }

  // Getters
  List<UserModel> get users => List.unmodifiable(_users);
  List<InventoryItem> get items => List.unmodifiable(_items);
  List<LoanModel> get loans => List.unmodifiable(_loans);
  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.role == UserRole.admin;

  // --- Auth & User Management ---
  bool login(String emailOrId, String password) {
    final cleanInput = emailOrId.trim().toLowerCase();
    final user = _users.firstWhere(
      (u) =>
          u.email.toLowerCase() == cleanInput ||
          u.identifier.toLowerCase() == cleanInput,
      orElse: () => _users.first,
    );
    _currentUser = user;
    notifyListeners();
    return true;
  }

  void switchUser(String userId) {
    final match = _users.firstWhere(
      (u) => u.id == userId,
      orElse: () => _users.first,
    );
    _currentUser = match;
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  bool registerUser({
    required String name,
    required String identifier,
    required String email,
    required UserRole role,
    required String department,
    required String unitName,
    required String phone,
  }) {
    final newUser = UserModel(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      identifier: identifier,
      email: email,
      role: role,
      department: department,
      unitName: unitName,
      phone: phone,
      isActive: true,
    );
    _users.insert(0, newUser);
    _currentUser = newUser;
    notifyListeners();
    return true;
  }

  void toggleUserStatus(String userId) {
    final index = _users.indexWhere((u) => u.id == userId);
    if (index != -1) {
      final user = _users[index];
      _users[index] = user.copyWith(isActive: !user.isActive);
      notifyListeners();
    }
  }

  void updateUser(UserModel updated) {
    final index = _users.indexWhere((u) => u.id == updated.id);
    if (index != -1) {
      _users[index] = updated;
      // If editing the currently logged-in user, sync it
      if (_currentUser?.id == updated.id) {
        _currentUser = updated;
      }
      notifyListeners();
    }
  }

  void deleteUser(String userId) {
    _users.removeWhere((u) => u.id == userId);
    notifyListeners();
  }

  void updateCurrentUser({
    String? name,
    String? phone,
    String? email,
  }) {
    if (_currentUser == null) return;
    _currentUser = _currentUser!.copyWith(
      name: name,
      phone: phone,
      email: email,
    );
    final index = _users.indexWhere((u) => u.id == _currentUser!.id);
    if (index != -1) {
      _users[index] = _currentUser!;
    }
    notifyListeners();
  }

  void deleteLoan(String loanId) {
    final loan = _loans.firstWhere(
      (l) => l.id == loanId,
      orElse: () => _loans.first,
    );
    // Restore stock if loan was active
    if (loan.status == LoanStatus.menungguPersetujuan ||
        loan.status == LoanStatus.disetujui ||
        loan.status == LoanStatus.sedangDipinjam) {
      final itemIndex = _items.indexWhere((it) => it.id == loan.itemId);
      if (itemIndex != -1) {
        final item = _items[itemIndex];
        _items[itemIndex] = item.copyWith(
          availableStock: (item.availableStock + loan.quantity).clamp(0, item.totalStock),
        );
      }
    }
    _loans.removeWhere((l) => l.id == loanId);
    notifyListeners();
  }

  // --- Inventory Item Management ---
  void addInventoryItem(InventoryItem item) {
    _items.insert(0, item);
    notifyListeners();
  }

  void updateInventoryItem(InventoryItem updated) {
    final index = _items.indexWhere((item) => item.id == updated.id);
    if (index != -1) {
      _items[index] = updated;
      notifyListeners();
    }
  }

  void deleteInventoryItem(String itemId) {
    _items.removeWhere((item) => item.id == itemId);
    notifyListeners();
  }

  void setItemVerification(String itemId, bool verified) {
    final index = _items.indexWhere((item) => item.id == itemId);
    if (index != -1) {
      _items[index] = _items[index].copyWith(isVerified: verified);
      notifyListeners();
    }
  }

  // Items owned by the currently logged-in unit (Prodi or UKM)
  List<InventoryItem> get myUnitItems {
    if (_currentUser == null) return [];
    if (isAdmin) return _items;
    return _items
        .where((item) =>
            item.ownerName.toLowerCase() == _currentUser!.unitName.toLowerCase())
        .toList();
  }

  // --- Loan Transactions & Workflows ---
  void createLoanRequest({
    required String itemId,
    required int quantity,
    required DateTime startDate,
    required DateTime endDate,
    required String purpose,
    String? notes,
  }) {
    final itemIndex = _items.indexWhere((it) => it.id == itemId);
    if (itemIndex == -1 || _currentUser == null) return;

    final item = _items[itemIndex];
    final days = endDate.difference(startDate).inDays.clamp(1, 365);
    final totalCost = item.rentalPricePerDay * quantity * days;
    final paymentStatus = totalCost > 0
        ? PaymentStatus.menungguPembayaran
        : PaymentStatus.gratis;

    final newLoan = LoanModel(
      id: 'loan_${DateTime.now().millisecondsSinceEpoch}',
      itemId: item.id,
      itemName: item.name,
      itemCategory: item.category,
      itemOwnerName: item.ownerName,
      itemLocation: item.location,
      borrowerId: _currentUser!.id,
      borrowerName: _currentUser!.name,
      borrowerIdentifier: _currentUser!.identifier,
      borrowerDepartment: _currentUser!.department,
      borrowerUnit: _currentUser!.unitName,
      borrowerPhone: _currentUser!.phone ?? '-',
      quantity: quantity,
      startDate: startDate,
      endDate: endDate,
      purpose: purpose,
      notes: notes,
      status: LoanStatus.menungguPersetujuan,
      createdAt: DateTime.now(),
      rentalPricePerDay: item.rentalPricePerDay,
      totalCost: totalCost,
      paymentStatus: paymentStatus,
    );

    _loans.insert(0, newLoan);

    // Temporarily reduce available stock or mark reserved
    final newAvailable = (item.availableStock - quantity).clamp(0, item.totalStock);
    _items[itemIndex] = item.copyWith(availableStock: newAvailable);

    notifyListeners();
  }

  void processPayment(String loanId, String method) {
    final index = _loans.indexWhere((l) => l.id == loanId);
    if (index != -1) {
      _loans[index] = _loans[index].copyWith(
        paymentStatus: PaymentStatus.sudahDibayar,
        paymentMethod: method,
        paidAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  void approveLoan(String loanId) {
    final index = _loans.indexWhere((l) => l.id == loanId);
    if (index != -1) {
      _loans[index] = _loans[index].copyWith(
        status: LoanStatus.disetujui,
        approvedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  void markAsBorrowed(String loanId) {
    final index = _loans.indexWhere((l) => l.id == loanId);
    if (index != -1) {
      _loans[index] = _loans[index].copyWith(
        status: LoanStatus.sedangDipinjam,
      );
      notifyListeners();
    }
  }

  void rejectLoan(String loanId, String reason) {
    final index = _loans.indexWhere((l) => l.id == loanId);
    if (index != -1) {
      final loan = _loans[index];
      _loans[index] = loan.copyWith(
        status: LoanStatus.ditolak,
        rejectionReason: reason,
      );

      // Restore stock back
      final itemIndex = _items.indexWhere((it) => it.id == loan.itemId);
      if (itemIndex != -1) {
        final item = _items[itemIndex];
        _items[itemIndex] = item.copyWith(
          availableStock: (item.availableStock + loan.quantity).clamp(0, item.totalStock),
        );
      }

      notifyListeners();
    }
  }

  void requestReturn(String loanId, String returnNotes) {
    final index = _loans.indexWhere((l) => l.id == loanId);
    if (index != -1) {
      _loans[index] = _loans[index].copyWith(
        status: LoanStatus.menungguKonfirmasiPengembalian,
        returnNotes: returnNotes,
      );
      notifyListeners();
    }
  }

  void confirmReturn(String loanId) {
    final index = _loans.indexWhere((l) => l.id == loanId);
    if (index != -1) {
      final loan = _loans[index];
      _loans[index] = loan.copyWith(
        status: LoanStatus.selesai,
        returnedAt: DateTime.now(),
      );

      // Restore available stock to pool
      final itemIndex = _items.indexWhere((it) => it.id == loan.itemId);
      if (itemIndex != -1) {
        final item = _items[itemIndex];
        _items[itemIndex] = item.copyWith(
          availableStock: (item.availableStock + loan.quantity).clamp(0, item.totalStock),
        );
      }

      notifyListeners();
    }
  }

  // Loans requested by current user (My Loans / Riwayat Saya)
  List<LoanModel> get myLoans {
    if (_currentUser == null) return [];
    return _loans.where((loan) => loan.borrowerId == _currentUser!.id).toList();
  }

  // Incoming loan requests for items owned by current user's unit
  List<LoanModel> get incomingLoanRequests {
    if (_currentUser == null) return [];
    if (isAdmin) return _loans;
    return _loans
        .where((loan) =>
            loan.itemOwnerName.toLowerCase() == _currentUser!.unitName.toLowerCase())
        .toList();
  }

  // Aggregated Counters
  int get totalAvailableItemsCount {
    return _items.fold(0, (sum, it) => sum + it.availableStock);
  }

  int get totalItemsCount {
    return _items.fold(0, (sum, it) => sum + it.totalStock);
  }

  int get totalActiveLoansCount {
    return _loans
        .where((l) =>
            l.status == LoanStatus.sedangDipinjam ||
            l.status == LoanStatus.disetujui ||
            l.status == LoanStatus.menungguKonfirmasiPengembalian)
        .length;
  }

  int get pendingApprovalsCount {
    if (isAdmin) {
      return _loans.where((l) => l.status == LoanStatus.menungguPersetujuan).length;
    }
    return incomingLoanRequests
        .where((l) => l.status == LoanStatus.menungguPersetujuan)
        .length;
  }
}


class ApiConstants {
  // Base URL configuration for Polinela backend API
  static const String baseUrl = 'https://api-inventra.polinela.ac.id/api/v1';

  // Auth Endpoints
  static const String loginEndpoint = '$baseUrl/auth/login';
  static const String registerEndpoint = '$baseUrl/auth/register';
  static const String profileEndpoint = '$baseUrl/auth/profile';

  // Inventory Endpoints
  static const String itemsEndpoint = '$baseUrl/inventory';
  static const String verifyItemEndpoint = '$baseUrl/inventory/verify';

  // Loan Transaction Endpoints
  static const String loansEndpoint = '$baseUrl/loans';
  static const String approveLoanEndpoint = '$baseUrl/loans/approve';
  static const String rejectLoanEndpoint = '$baseUrl/loans/reject';
  static const String returnLoanEndpoint = '$baseUrl/loans/return';
  static const String confirmReturnEndpoint = '$baseUrl/loans/confirm-return';

  // Users & Admin Endpoints
  static const String usersEndpoint = '$baseUrl/admin/users';
  static const String toggleUserEndpoint = '$baseUrl/admin/users/toggle-status';
  static const String statsEndpoint = '$baseUrl/admin/stats';

  // Headers
  static Map<String, String> defaultHeaders({String? token}) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
}


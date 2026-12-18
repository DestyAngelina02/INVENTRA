import '../../models/loan_model.dart';
import 'api_response.dart';

abstract class ILoanApiService {
  Future<ApiResponse<List<LoanModel>>> getMyLoans(String userId);
  Future<ApiResponse<List<LoanModel>>> getIncomingRequests(String unitName);
  Future<ApiResponse<LoanModel>> submitLoanRequest(LoanModel request);
  Future<ApiResponse<bool>> approveLoan(String loanId);
  Future<ApiResponse<bool>> rejectLoan(String loanId, String reason);
  Future<ApiResponse<bool>> requestReturn(String loanId, String returnNotes);
  Future<ApiResponse<bool>> confirmReturn(String loanId);
}

/// Ready-to-connect implementation when REST API backend is active.
class LoanApiService implements ILoanApiService {
  @override
  Future<ApiResponse<List<LoanModel>>> getMyLoans(String userId) async {
    // When backend endpoint (ApiConstants.loansEndpoint) is deployed:
    // return http.get(Uri.parse('${ApiConstants.loansEndpoint}?borrowerId=$userId'));
    return const ApiResponse(success: true, message: 'OK', data: []);
  }

  @override
  Future<ApiResponse<List<LoanModel>>> getIncomingRequests(String unitName) async {
    // return http.get(Uri.parse('${ApiConstants.loansEndpoint}?ownerUnit=$unitName'));
    return const ApiResponse(success: true, message: 'OK', data: []);
  }

  @override
  Future<ApiResponse<LoanModel>> submitLoanRequest(LoanModel request) async {
    // POST request to ApiConstants.loansEndpoint
    return ApiResponse(success: true, message: 'Pengajuan berhasil dikirim', data: request);
  }

  @override
  Future<ApiResponse<bool>> approveLoan(String loanId) async {
    // POST request to '${ApiConstants.approveLoanEndpoint}/$loanId'
    return const ApiResponse(success: true, message: 'Peminjaman disetujui', data: true);
  }

  @override
  Future<ApiResponse<bool>> rejectLoan(String loanId, String reason) async {
    // POST request to '${ApiConstants.rejectLoanEndpoint}/$loanId' with reason body
    return const ApiResponse(success: true, message: 'Peminjaman ditolak', data: true);
  }

  @override
  Future<ApiResponse<bool>> requestReturn(String loanId, String returnNotes) async {
    // POST request to '${ApiConstants.returnLoanEndpoint}/$loanId' with returnNotes
    return const ApiResponse(success: true, message: 'Pengajuan pengembalian dikirim', data: true);
  }

  @override
  Future<ApiResponse<bool>> confirmReturn(String loanId) async {
    // POST request to '${ApiConstants.confirmReturnEndpoint}/$loanId'
    return const ApiResponse(success: true, message: 'Pengembalian dikonfirmasi', data: true);
  }
}

import '../../models/inventory_item.dart';
import 'api_response.dart';

abstract class IInventoryApiService {
  Future<ApiResponse<List<InventoryItem>>> getItems({String? category, String? department, String? search});
  Future<ApiResponse<InventoryItem>> getItemById(String id);
  Future<ApiResponse<InventoryItem>> createItem(InventoryItem item);
  Future<ApiResponse<InventoryItem>> updateItem(InventoryItem item);
  Future<ApiResponse<bool>> deleteItem(String id);
  Future<ApiResponse<bool>> verifyItem(String id, bool isVerified);
}

/// Ready-to-connect implementation when REST API backend is active.
/// In the meantime, dummy data handles offline / local presentation seamlessly.
class InventoryApiService implements IInventoryApiService {
  @override
  Future<ApiResponse<List<InventoryItem>>> getItems({
    String? category,
    String? department,
    String? search,
  }) async {
    // When backend endpoint (ApiConstants.itemsEndpoint) is deployed,
    // invoke http.get(...) here with query params.
    return const ApiResponse(
      success: true,
      message: 'Data inventaris berhasil diambil',
      data: [],
    );
  }

  @override
  Future<ApiResponse<InventoryItem>> getItemById(String id) async {
    return ApiResponse.error('Item tidak ditemukan', statusCode: 404);
  }

  @override
  Future<ApiResponse<InventoryItem>> createItem(InventoryItem item) async {
    // POST request to ApiConstants.itemsEndpoint
    return ApiResponse(success: true, message: 'Barang berhasil disimpan', data: item);
  }

  @override
  Future<ApiResponse<InventoryItem>> updateItem(InventoryItem item) async {
    // PUT request to '${ApiConstants.itemsEndpoint}/${item.id}'
    return ApiResponse(success: true, message: 'Barang berhasil diperbarui', data: item);
  }

  @override
  Future<ApiResponse<bool>> deleteItem(String id) async {
    // DELETE request to '${ApiConstants.itemsEndpoint}/$id'
    return const ApiResponse(success: true, message: 'Barang berhasil dihapus', data: true);
  }

  @override
  Future<ApiResponse<bool>> verifyItem(String id, bool isVerified) async {
    // POST request to ApiConstants.verifyItemEndpoint
    return ApiResponse(
      success: true,
      message: 'Status verifikasi berhasil diperbarui',
      data: isVerified,
    );
  }
}

import '../model/category_model.dart';
import '../model/farmer_model.dart';
import '../model/trade_model.dart';

abstract class TradeRepository {
  Future<List<TradeModel>> getAllTrades({Map<String, dynamic>? queryParameters});
  Future<TradeModel> getTradeById(String tradeId);
  Future<TradeModel> createTrade(Map<String, dynamic> tradeData);
  Future<TradeModel> updateTrade(String tradeId, Map<String, dynamic> updateData);
  Future<void> deleteTrade(String tradeId);
  Future<Map<String, dynamic>> bookTrade({
    required String tradeId,
    required String fpcId,
    required String farmerId,
  });
  Future<List<Map<String, dynamic>>> getAllBookedTrades();
  Future<List<CategoryModel>> getAllCategories();
  Future<List<FarmerModel>> getAllFarmers();
  Future<void> saveTrade(String tradeId);
  Future<List<TradeModel>> getSavedTrades();
  Future<List<Map<String, dynamic>>> getTradeUpdates(String tradeId);
  Future<Map<String, dynamic>> uploadVideo(
    String filePath, {
    List<int>? fileBytes,
    String? fileName,
  });
  Future<Map<String, dynamic>> uploadPhoto(
    String filePath, {
    List<int>? fileBytes,
    String? fileName,
  });
  Future<void> postTradeUpdate(String tradeId, Map<String, dynamic> payload);
  Future<Map<String, dynamic>> getFpcRatings(String fpcId);
  Future<Map<String, dynamic>> getFarmerDetails(String farmerId);
  Future<Map<String, dynamic>> getFpcDetails(String fpcId);
}

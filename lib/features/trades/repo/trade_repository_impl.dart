import 'package:flutter/foundation.dart';
import '../../../../utils/dependency_locator.dart';
import 'dart:io';
import 'dart:convert';
import '../../../../utils/misc/logger_service.dart';
import '../../../../utils/networks/end_point.dart';
import '../../../../utils/networks/network_service.dart';
import 'package:dio/dio.dart';
import '../model/category_model.dart';
import '../model/farmer_model.dart';
import '../model/trade_model.dart';
import 'trade_repository.dart';

class TradeRepositoryImpl implements TradeRepository {
  int lastFarmersTotalCount = 0;
  int lastBookedTradesTotalCount = 0;

  NetworkService get _networkService => getIt<NetworkService>();

  @override
  Future<List<TradeModel>> getAllTrades({Map<String, dynamic>? queryParameters}) async {
    try {
      final response = await _networkService.getRequest(
        EndPoint.tradesUrl,
        baseUrl: EndPoint.appBaseUrl,
        queryParameters: queryParameters,
      );

      debugPrint("RAW TRADES RESPONSE: $response");

      if (response != null) {
        List dynamicList = [];
        if (response is List) {
          dynamicList = response;
        } else if (response is Map<String, dynamic> && response['data'] is List) {
          dynamicList = response['data'] as List;
        } else if (response is Map<String, dynamic> && response['trades'] is List) {
          dynamicList = response['trades'] as List;
        }

        return dynamicList
            .whereType<Map<String, dynamic>>()
            .map((json) => TradeModel.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      LoggerService.log("Error in getAllTrades: $e");
      return [];
    }
  }

  @override
  Future<TradeModel> getTradeById(String tradeId) async {
    final response = await _networkService.getRequest(
      EndPoint.tradeByIdUrl(tradeId),
      baseUrl: EndPoint.appBaseUrl,
    );

    if (response != null) {
      Map<String, dynamic>? dataMap;
      if (response is Map<String, dynamic>) {
        if (response['data'] is Map<String, dynamic>) {
          dataMap = response['data'] as Map<String, dynamic>;
        } else {
          dataMap = response;
        }
      }
      if (dataMap != null) {
        return TradeModel.fromJson(dataMap);
      }
    }
    throw Exception("Failed to load trade details ($tradeId)");
  }

  @override
  Future<TradeModel> createTrade(Map<String, dynamic> tradeData) async {
    try {
      final response = await _networkService.postRequest(
        EndPoint.tradesUrl,
        baseUrl: EndPoint.appBaseUrl,
        body: tradeData,
      );

      if (response != null && response is Map<String, dynamic>) {
        if (response['success'] == true || response['data'] != null || response['id'] != null) {
          final dataMap = response['data'] is Map<String, dynamic>
              ? response['data'] as Map<String, dynamic>
              : response;
          return TradeModel.fromJson(dataMap);
        }
        throw Exception(response['message'] ?? "Failed to create trade");
      }
      throw Exception("Failed to create trade. No response received.");
    } on DioException catch (e) {
      if (e.response?.data != null && e.response?.data is Map) {
        final data = e.response!.data as Map;
        throw Exception(data['message'] ?? data['error'] ?? e.message);
      }
      throw Exception(e.message ?? "Failed to create trade");
    }
  }

  @override
  Future<TradeModel> updateTrade(String tradeId, Map<String, dynamic> updateData) async {
    try {
      final response = await _networkService.putRequest(
        EndPoint.tradeByIdUrl(tradeId),
        body: updateData,
      );

      if (response != null && response is Map<String, dynamic>) {
        if (response['success'] == true || response['data'] != null || response['id'] != null) {
          final dataMap = response['data'] is Map<String, dynamic>
              ? response['data'] as Map<String, dynamic>
              : response;
          return TradeModel.fromJson(dataMap);
        }
        throw Exception(response['message'] ?? "Failed to update trade");
      }
      throw Exception("Failed to update trade ($tradeId)");
    } on DioException catch (e) {
      if (e.response?.data != null && e.response?.data is Map) {
        final data = e.response!.data as Map;
        throw Exception(data['message'] ?? data['error'] ?? e.message);
      }
      throw Exception(e.message ?? "Failed to update trade");
    }
  }

  @override
  Future<void> deleteTrade(String tradeId) async {
    final response = await _networkService.deleteRequest(
      EndPoint.tradeByIdUrl(tradeId),
    );

    if (response != null && response is Map<String, dynamic>) {
      if (response['success'] == true || response['status'] == 200 || response['message'] != null) {
        return;
      }
      if (response['success'] == false) {
        throw Exception(response['message'] ?? "Failed to delete trade");
      }
    }
  }

  @override
  Future<Map<String, dynamic>> bookTrade({
    required String tradeId,
    required String fpcId,
    required String farmerId,
  }) async {
    try {
      final payload = {
        "trade_id": tradeId,
        "fpc_id": fpcId,
        "farmer_id": farmerId,
      };
      LoggerService.log("Booking trade with payload: $payload");

      final response = await _networkService.postRequest(
        EndPoint.bookTradesUrl,
        baseUrl: EndPoint.appBaseUrl,
        body: payload,
      );

      if (response != null && response is Map<String, dynamic>) {
        if (response['success'] == true || response['data'] != null || response['id'] != null || response['status'] == 200 || response['status'] == 201) {
          return response;
        }
        if (response['success'] == false) {
          throw Exception(response['message'] ?? "Failed to book trade");
        }
        return response;
      }
      throw Exception("No response received from booking API.");
    } on DioException catch (e) {
      if (e.response?.data != null && e.response?.data is Map) {
        final data = e.response!.data as Map;
        throw Exception(data['message'] ?? data['error'] ?? e.message);
      }
      throw Exception(e.message ?? "Failed to book trade");
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getAllBookedTrades() async {
    try {
      final response = await _networkService.getRequest(
        EndPoint.bookTradesUrl,
        baseUrl: EndPoint.appBaseUrl,
      );

      if (response != null) {
        if (response is Map) {
          if (response['pagination'] is Map && response['pagination']['total'] != null) {
            final tot = response['pagination']['total'];
            lastBookedTradesTotalCount = tot is num ? tot.toInt() : (int.tryParse(tot.toString()) ?? 0);
          } else if (response['total'] != null) {
            final tot = response['total'];
            lastBookedTradesTotalCount = tot is num ? tot.toInt() : (int.tryParse(tot.toString()) ?? 0);
          }
        }

        List dynamicList = [];
        if (response is List) {
          dynamicList = response;
        } else if (response is Map<String, dynamic> && response['data'] is List) {
          dynamicList = response['data'] as List;
        } else if (response is Map<String, dynamic> && response['book_trades'] is List) {
          dynamicList = response['book_trades'] as List;
        }

        return dynamicList
            .whereType<Map<String, dynamic>>()
            .map((item) => item)
            .toList();
      }
      return [];
    } catch (e) {
      LoggerService.log("Error in getAllBookedTrades: $e");
      return [];
    }
  }

  @override
  Future<List<CategoryModel>> getAllCategories() async {
    try {
      final response = await _networkService.getRequest(
        EndPoint.categoriesUrl,
        baseUrl: EndPoint.appBaseUrl,
      );

      if (response != null) {
        List dynamicList = [];
        if (response is List) {
          dynamicList = response;
        } else if (response is Map<String, dynamic> && response['data'] is List) {
          dynamicList = response['data'] as List;
        } else if (response is Map<String, dynamic> && response['categories'] is List) {
          dynamicList = response['categories'] as List;
        }

        return dynamicList.map((item) => CategoryModel.fromDynamic(item)).toList();
      }
      return [];
    } catch (e) {
      LoggerService.log("Error in getAllCategories: $e");
      return [];
    }
  }

  @override
  Future<List<FarmerModel>> getAllFarmers() async {
    try {
      final response = await _networkService.getRequest(
        EndPoint.farmersUrl,
        baseUrl: EndPoint.appBaseUrl,
      );

      if (response != null) {
        if (response is Map) {
          if (response['total'] != null) {
            final tot = response['total'];
            lastFarmersTotalCount = tot is num ? tot.toInt() : (int.tryParse(tot.toString()) ?? 0);
          } else if (response['pagination'] is Map && response['pagination']['total'] != null) {
            final tot = response['pagination']['total'];
            lastFarmersTotalCount = tot is num ? tot.toInt() : (int.tryParse(tot.toString()) ?? 0);
          }
        }

        List dynamicList = [];
        if (response is List) {
          dynamicList = response;
        } else if (response is Map<String, dynamic> && response['data'] is List) {
          dynamicList = response['data'] as List;
        } else if (response is Map<String, dynamic> && response['farmers'] is List) {
          dynamicList = response['farmers'] as List;
        }

        return dynamicList
            .whereType<Map<String, dynamic>>()
            .map((json) => FarmerModel.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      LoggerService.log("Error in getAllFarmers: $e");
      return [];
    }
  }

  @override
  Future<void> saveTrade(String tradeId) async {
    try {
      await _networkService.postRequest(
        EndPoint.saveTradeUrl(tradeId),
        baseUrl: EndPoint.appBaseUrl,
        body: {},
      );
    } catch (e) {
      LoggerService.log("Error in saveTrade: $e");
      throw Exception("Failed to save trade: $e");
    }
  }

  @override
  Future<List<TradeModel>> getSavedTrades() async {
    try {
      final response = await _networkService.getRequest(
        EndPoint.savedTradesUrl,
        baseUrl: EndPoint.appBaseUrl,
      );

      if (response != null) {
        List dynamicList = [];
        if (response is List) {
          dynamicList = response;
        } else if (response is Map<String, dynamic> && response['data'] is List) {
          dynamicList = response['data'] as List;
        } else if (response is Map<String, dynamic> && response['saved_trades'] is List) {
          dynamicList = response['saved_trades'] as List;
        } else if (response is Map<String, dynamic> && response['trades'] is List) {
          dynamicList = response['trades'] as List;
        }

        return dynamicList.map((item) {
          if (item is Map<String, dynamic>) {
            if (item['trade'] is Map<String, dynamic>) {
              return TradeModel.fromJson(item['trade'] as Map<String, dynamic>);
            }
            return TradeModel.fromJson(item);
          }
          return null;
        }).whereType<TradeModel>().toList();
      }
      return [];
    } catch (e) {
      LoggerService.log("Error in getSavedTrades: $e");
      return [];
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getTradeUpdates(String tradeId) async {
    try {
      final response = await _networkService.getRequest(
        EndPoint.tradeUpdatesUrl(tradeId),
        baseUrl: EndPoint.appBaseUrl,
      );
      if (response != null) {
        List dynamicList = [];
        if (response is List) {
          dynamicList = response;
        } else if (response is Map<String, dynamic> && response['data'] is List) {
          dynamicList = response['data'] as List;
        } else if (response is Map<String, dynamic> && response['updates'] is List) {
          dynamicList = response['updates'] as List;
        }
        return dynamicList.whereType<Map<String, dynamic>>().toList();
      }
      return [];
    } catch (e) {
      LoggerService.log("Error in getTradeUpdates: $e");
      return [];
    }
  }

  @override
  Future<Map<String, dynamic>> uploadVideo(
    String filePath, {
    List<int>? fileBytes,
    String? fileName,
  }) async {
    try {
      final isWebBlob = kIsWeb || filePath.startsWith('blob:');
      final response = await _networkService.postFileRequest(
        EndPoint.uploadVideoUrl,
        filePath: isWebBlob ? null : filePath,
        fileBytes: fileBytes,
        fileName: fileName ?? (isWebBlob ? "video.mp4" : filePath.split('/').last),
      );
      if (response is Map<String, dynamic>) {
        return response;
      }
      return {};
    } catch (e) {
      LoggerService.log("Error in uploadVideo: $e");
      String errMsg = e.toString();
      if (e is DioException) {
        final resData = e.response?.data;
        final serverMessage = resData is Map ? (resData['message'] ?? resData['error']) : null;
        if (serverMessage != null) {
          errMsg = "$serverMessage (Status: ${e.response?.statusCode})";
        } else if (e.response?.statusCode == 413) {
          errMsg = "Video size is too large. Please upload a smaller video (Status 413).";
        } else {
          errMsg = "Server error ${e.response?.statusCode}: ${e.message}";
        }
      }
      throw Exception(errMsg);
    }
  }

  @override
  Future<Map<String, dynamic>> uploadPhoto(
    String filePath, {
    List<int>? fileBytes,
    String? fileName,
  }) async {
    try {
      final isWebBlob = kIsWeb || filePath.startsWith('blob:');
      final response = await _networkService.postFileRequest(
        EndPoint.uploadPhotoUrl,
        filePath: isWebBlob ? null : filePath,
        fileBytes: fileBytes,
        fileName: fileName ?? (isWebBlob ? "photo.png" : filePath.split('/').last),
      );
      if (response is Map<String, dynamic>) {
        return response;
      }
      return {};
    } catch (e) {
      LoggerService.log("Error in uploadPhoto: $e");
      String errMsg = e.toString();
      if (e is DioException) {
        final resData = e.response?.data;
        final serverMessage = resData is Map ? (resData['message'] ?? resData['error']) : null;
        if (serverMessage != null) {
          errMsg = "$serverMessage (Status: ${e.response?.statusCode})";
        } else if (e.response?.statusCode == 413) {
          errMsg = "Photo size is too large. Please upload a smaller image (Status 413).";
        } else {
          errMsg = "Server error ${e.response?.statusCode}: ${e.message}";
        }
      }
      throw Exception(errMsg);
    }
  }

  @override
  Future<void> postTradeUpdate(String tradeId, Map<String, dynamic> payload) async {
    try {
      await _networkService.postRequest(
        EndPoint.tradeUpdatesUrl(tradeId),
        baseUrl: EndPoint.appBaseUrl,
        body: payload,
      );
    } catch (e) {
      LoggerService.log("Error in postTradeUpdate: $e");
      throw Exception("Failed to post trade update: $e");
    }
  }

  @override
  Future<Map<String, dynamic>> getFpcRatings(String fpcId) async {
    try {
      final response = await _networkService.getRequest(
        EndPoint.fpcRatingsUrl(fpcId),
        baseUrl: EndPoint.appBaseUrl,
      );
      if (response is Map<String, dynamic>) return response;
      return {};
    } catch (e) {
      LoggerService.log("Error in getFpcRatings: $e");
      return {};
    }
  }

  @override
  Future<Map<String, dynamic>> getFarmerDetails(String farmerId) async {
    try {
      final response = await _networkService.getRequest(
        EndPoint.farmerDetailsUrl(farmerId),
        baseUrl: EndPoint.appBaseUrl,
      );
      if (response is Map<String, dynamic>) {
        return response['data'] is Map<String, dynamic>
            ? response['data'] as Map<String, dynamic>
            : response;
      }
      return {};
    } catch (e) {
      LoggerService.log("Error in getFarmerDetails: $e");
      return {};
    }
  }

  @override
  Future<Map<String, dynamic>> getFpcDetails(String fpcId) async {
    try {
      final response = await _networkService.getRequest(
        EndPoint.fpcDetailsUrl(fpcId),
        baseUrl: EndPoint.appBaseUrl,
      );
      if (response is Map<String, dynamic>) {
        return response['data'] is Map<String, dynamic>
            ? response['data'] as Map<String, dynamic>
            : response;
      }
      return {};
    } catch (e) {
      LoggerService.log("Error in getFpcDetails: $e");
      return {};
    }
  }
}

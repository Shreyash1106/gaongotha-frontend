import 'package:get/get.dart';
import '../../../../utils/misc/logger_service.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';
import '../../marketplace/controller/marketplace_controller.dart';
import '../../trades/controller/trades_controller.dart';
import '../../trades/repo/trade_repository.dart';
import '../../trades/repo/trade_repository_impl.dart';

class BookingController extends GetxController {
  final TradeRepository _tradeRepository = TradeRepositoryImpl();

  final RxString selectedPaymentMethod = 'UPI'.obs; // 'UPI', 'Credit / debit card', 'Net banking', 'Wallet balance'
  final RxBool isProcessingPayment = false.obs;

  // Selected trade info
  final RxString tradeTitle = '100 Broiler Birds'.obs;
  final RxString batchNumber = 'Batch #24'.obs;
  final RxDouble inputAdvancePayable = 12500.0.obs;
  final RxString contractDuration = '4 months'.obs;
  final RxString fpcName = 'AgriExec Partners Pvt Ltd'.obs;
  final RxString lotIdentifier = 'Shed B-14, Namakkal, TN (segregated)'.obs;
  final RxString contractId = 'GNT-24681'.obs;
  final RxString expectedCompletion = '4 Nov 2026'.obs;

  // Booking IDs
  final RxString tradeId = ''.obs;
  final RxString fpcId = ''.obs;
  final RxString farmerId = ''.obs;
  MarketplaceTradeItem? currentTradeItem;

  void selectPaymentMethod(String method) {
    selectedPaymentMethod.value = method;
  }

  void proceedToPayment() {
    AppRouter.push(AppRoutes.paymentScreen, extra: currentTradeItem);
  }

  Future<void> initTradeDetails(MarketplaceTradeItem tradeItem) async {
    currentTradeItem = tradeItem;
    tradeTitle.value = tradeItem.title;
    batchNumber.value = tradeItem.batchNumber;
    inputAdvancePayable.value = tradeItem.inputAdvance;
    contractDuration.value = tradeItem.duration;

    tradeId.value = tradeItem.id;
    final raw = tradeItem.rawTradeModel;
    if (raw != null) {
      if (raw.fpcId != null && raw.fpcId!.trim().isNotEmpty) {
        fpcId.value = raw.fpcId!.trim();
      }
      if (raw.farmerId != null && raw.farmerId!.trim().isNotEmpty) {
        farmerId.value = raw.farmerId!.trim();
      }
      if (raw.fpcName != null && raw.fpcName!.trim().isNotEmpty) {
        fpcName.value = raw.fpcName!;
      }
      if (raw.lotIdentifier.trim().isNotEmpty) {
        lotIdentifier.value = raw.lotIdentifier;
      }
    }

    // Check if fpcId or farmerId is missing and try to recover from TradesController or API
    if (fpcId.value.isEmpty || farmerId.value.isEmpty) {
      if (Get.isRegistered<TradesController>()) {
        final tradesCtrl = Get.find<TradesController>();
        final found = tradesCtrl.allTrades.firstWhereOrNull((t) => t.id == tradeId.value);
        if (found != null) {
          if (found.fpcId != null && found.fpcId!.trim().isNotEmpty) fpcId.value = found.fpcId!.trim();
          if (found.farmerId != null && found.farmerId!.trim().isNotEmpty) farmerId.value = found.farmerId!.trim();
        }
      }

      if (fpcId.value.isEmpty || farmerId.value.isEmpty) {
        try {
          LoggerService.log("Fetching trade details from API for tradeId: ${tradeId.value} to get fpc_id and farmer_id");
          final fetched = await _tradeRepository.getTradeById(tradeId.value);
          if (fetched.fpcId != null && fetched.fpcId!.trim().isNotEmpty) {
            fpcId.value = fetched.fpcId!.trim();
          }
          if (fetched.farmerId != null && fetched.farmerId!.trim().isNotEmpty) {
            farmerId.value = fetched.farmerId!.trim();
          }
        } catch (e) {
          LoggerService.log("Could not fetch full trade details for booking: $e");
        }
      }
    }
    LoggerService.log("Booking initialized -> tradeId: '${tradeId.value}', fpcId: '${fpcId.value}', farmerId: '${farmerId.value}'");
  }

  Future<void> confirmAndPay() async {
    if (tradeId.value.isEmpty) {
      ToastServices.error("Booking Error", "Trade ID is missing.");
      return;
    }
    if (fpcId.value.isEmpty || farmerId.value.isEmpty) {
      try {
        final fetched = await _tradeRepository.getTradeById(tradeId.value);
        if (fetched.fpcId != null && fetched.fpcId!.trim().isNotEmpty) fpcId.value = fetched.fpcId!.trim();
        if (fetched.farmerId != null && fetched.farmerId!.trim().isNotEmpty) farmerId.value = fetched.farmerId!.trim();
      } catch (_) {}
    }

    if (fpcId.value.isEmpty || farmerId.value.isEmpty) {
      ToastServices.error("Booking Error", "FPC ID or Farmer ID is missing for this trade lot.");
      return;
    }

    try {
      isProcessingPayment.value = true;
      await _tradeRepository.bookTrade(
        tradeId: tradeId.value,
        fpcId: fpcId.value,
        farmerId: farmerId.value,
      );
      isProcessingPayment.value = false;

      if (Get.isRegistered<TradesController>()) {
        final tradesCtrl = Get.find<TradesController>();
        tradesCtrl.bookedTradeIds.add(tradeId.value);
        tradesCtrl.fetchBookedTrades();
      }

      ToastServices.success("Payment Successful", "Your input advance of ₹${inputAdvancePayable.value.toInt()} has been received and trade is booked!");
      AppRouter.go(AppRoutes.tradeBookedSuccess);
    } catch (e) {
      isProcessingPayment.value = false;
      final msg = e.toString().replaceAll('Exception: ', '');
      ToastServices.error("Booking Failed", msg);
    }
  }

  void viewMyTrades() {
    AppRouter.go(AppRoutes.myTrades);
  }

  void downloadReceipt() {
    ToastServices.message("Download Started", "Receipt for contract ${contractId.value} is downloading...");
  }
}


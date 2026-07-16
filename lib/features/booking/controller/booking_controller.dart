import 'package:get/get.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';

class BookingController extends GetxController {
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

  void selectPaymentMethod(String method) {
    selectedPaymentMethod.value = method;
  }

  void proceedToPayment() {
    AppRouter.push(AppRoutes.paymentScreen);
  }

  Future<void> confirmAndPay() async {
    isProcessingPayment.value = true;
    await Future.delayed(const Duration(milliseconds: 1000));
    isProcessingPayment.value = false;

    ToastServices.success("Payment Successful", "Your input advance of ₹${inputAdvancePayable.value.toInt()} has been received.");
    AppRouter.go(AppRoutes.tradeBookedSuccess);
  }

  void viewMyTrades() {
    AppRouter.go(AppRoutes.myTrades);
  }

  void downloadReceipt() {
    ToastServices.message("Download Started", "Receipt for contract ${contractId.value} is downloading...");
  }
}

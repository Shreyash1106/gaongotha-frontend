import 'package:go_router/go_router.dart';
import '../route_config.dart';
import '../app_routes.dart';
import '../../../features/home/view/buyer_main_shell_screen.dart';
import '../../../features/marketplace/view/marketplace_screen.dart';
import '../../../features/marketplace/controller/marketplace_controller.dart';
import '../../../features/trades/view/trade_detail_screen.dart';
import '../../../features/trades/view/manage_trade_deal_screen.dart';
import '../../../features/trades/view/post_update_screen.dart';
import '../../../features/trades/view/my_trades_screen.dart';
import '../../../features/booking/view/booking_closing_soon_screen.dart';
import '../../../features/booking/view/forward_purchase_agreement_screen.dart';
import '../../../features/booking/view/payment_screen.dart';
import '../../../features/booking/view/trade_booked_success_screen.dart';
import '../../../features/trades/view/create_trade_screen.dart';
import '../../../features/trades/model/trade_model.dart';

class MainRoutesModel extends RouteModule {
  @override
  String get moduleName => 'MainRoutes';

  @override
  List<RouteBase> get routes => [
        GoRoute(
          path: AppRoutes.fpcDashboard,
          name: AppRoutes.fpcDashboard,
          builder: (context, state) => const BuyerMainShellScreen(),
        ),
        GoRoute(
          path: AppRoutes.farmerPartnerDashboard,
          name: AppRoutes.farmerPartnerDashboard,
          builder: (context, state) => const BuyerMainShellScreen(),
        ),
        GoRoute(
          path: AppRoutes.createTrade,
          name: AppRoutes.createTrade,
          builder: (context, state) {
            final tradeItem = state.extra is TradeModel ? state.extra as TradeModel : null;
            return CreateTradeScreen(tradeToEdit: tradeItem);
          },
        ),
        GoRoute(
          path: AppRoutes.marketplace,
          name: AppRoutes.marketplace,
          builder: (context, state) => const MarketplaceScreen(),
        ),
        GoRoute(
          path: AppRoutes.tradeDetail,
          name: AppRoutes.tradeDetail,
          builder: (context, state) {
            final tradeItem = state.extra is MarketplaceTradeItem
                ? state.extra as MarketplaceTradeItem
                : null;
            final apiTrade = state.extra is TradeModel ? state.extra as TradeModel : null;
            return TradeDetailScreen(tradeItem: tradeItem, apiTrade: apiTrade);
          },
        ),
        GoRoute(
          path: AppRoutes.manageTradeDeal,
          name: AppRoutes.manageTradeDeal,
          builder: (context, state) => const ManageTradeDealScreen(),
        ),
        GoRoute(
          path: AppRoutes.postUpdate,
          name: AppRoutes.postUpdate,
          builder: (context, state) => const PostUpdateScreen(),
        ),
        GoRoute(
          path: AppRoutes.myTrades,
          name: AppRoutes.myTrades,
          builder: (context, state) => const MyTradesScreen(),
        ),
        GoRoute(
          path: AppRoutes.bookingClosingSoon,
          name: AppRoutes.bookingClosingSoon,
          builder: (context, state) => const BookingClosingSoonScreen(),
        ),
        GoRoute(
          path: AppRoutes.forwardPurchaseAgreement,
          name: AppRoutes.forwardPurchaseAgreement,
          builder: (context, state) {
            final tradeItem = state.extra is MarketplaceTradeItem
                ? state.extra as MarketplaceTradeItem
                : null;
            return ForwardPurchaseAgreementScreen(tradeItem: tradeItem);
          },
        ),
        GoRoute(
          path: AppRoutes.paymentScreen,
          name: AppRoutes.paymentScreen,
          builder: (context, state) => const PaymentScreen(),
        ),
        GoRoute(
          path: AppRoutes.tradeBookedSuccess,
          name: AppRoutes.tradeBookedSuccess,
          builder: (context, state) => const TradeBookedSuccessScreen(),
        ),
      ];
}

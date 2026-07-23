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
import '../../../features/trades/controller/trades_controller.dart';
import '../../../features/admin_dashboard/view/admin_dashboard_screen.dart';
import '../../../features/explore/view/fpc_profile_screen.dart';
import '../../../features/explore/view/farmer_profile_screen.dart';
import '../../../features/explore/view/write_review_screen.dart';
import '../../../features/explore/model/fpc_model.dart';
import '../../../features/trades/model/farmer_model.dart';
import '../../../features/profile/view/language_screen.dart';

class MainRoutesModel extends RouteModule {
  @override
  String get moduleName => 'MainRoutes';

  @override
  List<RouteBase> get routes => [
        GoRoute(
          path: AppRoutes.adminDashboard,
          name: AppRoutes.adminDashboard,
          builder: (context, state) => const AdminDashboardScreen(),
        ),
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
            MarketplaceTradeItem? tradeItem;
            TradeModel? apiTrade;
            bool isBooked = false;
            BuyerContractItem? contract;

            if (state.extra is Map) {
              final map = state.extra as Map;
              if (map['tradeItem'] is MarketplaceTradeItem) tradeItem = map['tradeItem'];
              if (map['apiTrade'] is TradeModel) apiTrade = map['apiTrade'];
              if (map['isBooked'] is bool) isBooked = map['isBooked'];
              if (map['contract'] is BuyerContractItem) contract = map['contract'];
            } else if (state.extra is MarketplaceTradeItem) {
              tradeItem = state.extra as MarketplaceTradeItem;
            } else if (state.extra is TradeModel) {
              apiTrade = state.extra as TradeModel;
            }

            return TradeDetailScreen(
              tradeItem: tradeItem,
              apiTrade: apiTrade,
              isBooked: isBooked,
              contract: contract,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.manageTradeDeal,
          name: AppRoutes.manageTradeDeal,
          builder: (context, state) => ManageTradeDealScreen(extra: state.extra),
        ),
        GoRoute(
          path: AppRoutes.postUpdate,
          name: AppRoutes.postUpdate,
          builder: (context, state) => PostUpdateScreen(extra: state.extra),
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
            final extra = state.extra;
            MarketplaceTradeItem? tradeItem;
            if (extra is MarketplaceTradeItem) {
              tradeItem = extra;
            } else if (extra is Map<String, dynamic> && extra['tradeItem'] is MarketplaceTradeItem) {
              tradeItem = extra['tradeItem'];
            }
            return ForwardPurchaseAgreementScreen(tradeItem: tradeItem);
          },
        ),
        GoRoute(
          path: AppRoutes.paymentScreen,
          name: AppRoutes.paymentScreen,
          builder: (context, state) {
            final extra = state.extra;
            MarketplaceTradeItem? tradeItem;
            if (extra is MarketplaceTradeItem) {
              tradeItem = extra;
            } else if (extra is Map<String, dynamic> && extra['tradeItem'] is MarketplaceTradeItem) {
              tradeItem = extra['tradeItem'];
            }
            return PaymentScreen(tradeItem: tradeItem);
          },
        ),
        GoRoute(
          path: AppRoutes.tradeBookedSuccess,
          name: AppRoutes.tradeBookedSuccess,
          builder: (context, state) => const TradeBookedSuccessScreen(),
        ),
        GoRoute(
          path: AppRoutes.fpcProfile,
          name: AppRoutes.fpcProfile,
          builder: (context, state) {
            final extra = state.extra;
            if (extra is FpcModel) {
              return FpcProfileScreen(fpc: extra);
            } else if (extra is FarmerModel) {
              return FpcProfileScreen(farmer: extra);
            }
            return const FpcProfileScreen();
          },
        ),
        GoRoute(
          path: AppRoutes.farmerProfile,
          name: AppRoutes.farmerProfile,
          builder: (context, state) {
            final extra = state.extra;
            if (extra is FarmerModel) {
              return FarmerProfileScreen(farmer: extra);
            }
            return const FarmerProfileScreen();
          },
        ),
        GoRoute(
          path: AppRoutes.writeReview,
          name: AppRoutes.writeReview,
          builder: (context, state) {
            final extra = state.extra as WriteReviewArgs?;
            return WriteReviewScreen(args: extra);
          },
        ),
        GoRoute(
          path: AppRoutes.language,
          name: AppRoutes.language,
          builder: (context, state) => const LanguageScreen(),
        ),
      ];
}

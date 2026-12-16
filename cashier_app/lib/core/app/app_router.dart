import 'package:cashier/core/models/app_user.dart';
import 'package:cashier/features/clients/application/pages/clients_page.dart';
import 'package:cashier/features/home/application/pages/home.dart';
import 'package:cashier/features/income/application/pages/income.dart';
import 'package:cashier/features/items/application/pages/add_items.dart';
import 'package:cashier/features/outcome/application/pages/outcome.dart';
import 'package:cashier/features/stock/application/pages/stock.dart';
import 'package:cashier/features/stock/application/pages/item_types_page.dart';
import 'package:cashier/features/stats/application/pages/stats.dart';
import 'package:cashier/features/outcome/application/pages/printing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cashier/features/printing/application/bloc/printing_bloc.dart';
import 'package:cashier/features/printing/application/bloc/printing_event.dart';
import 'package:cashier/features/printing/domain/models/printing_cart.dart';
import 'package:cashier/features/printing/domain/models/printing_item.dart';
import 'package:cashier/features/printing/domain/models/printing_client.dart';
import 'package:cashier/features/printing/domain/models/printing_user.dart';
import 'package:cashier/features/stats/application/pages/history.dart';
import 'package:cashier/features/stats/application/pages/controle.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
        );
      
      case '/home':
        final args = settings.arguments as Map<String, dynamic>?;
        final user = args?['user'] as AppUser?;
        return MaterialPageRoute(
          builder: (_) => Home(user: user ?? AppUser(uid: '')),
        );
      
      case '/income':
        return MaterialPageRoute(
          builder: (_) => const Income(),
        );
      
      case '/outcome':
        return MaterialPageRoute(
          builder: (_) => const Outcome(),
        );
      
      case '/stock':
        return MaterialPageRoute(
          builder: (_) => const Stock(),
        );
      
      case '/stock/additem':
        return MaterialPageRoute(
          builder: (_) => const AddItems(),
        );
      
      case '/item-types':
        return MaterialPageRoute(
          builder: (_) => const ItemTypesPage(),
        );
      
      case '/clients':
        final args = settings.arguments as Map<String, dynamic>?;
        final user = args?['user'] as AppUser?;
        return MaterialPageRoute(
          builder: (_) => ClientsPage(user: user ?? AppUser(uid: '')),
        );
      
      case '/clients/add':
        final args = settings.arguments as Map<String, dynamic>?;
        final user = args?['user'] as AppUser?;
        return MaterialPageRoute(
          builder: (_) => ClientsPage(user: user ?? AppUser(uid: '')),
        );
      
      case '/clients/outcome':
        return MaterialPageRoute(
          builder: (_) => const Outcome(),
        );
      
      case '/stats':
        final args = settings.arguments as Map<String, dynamic>?;
        final user = args?['user'] as AppUser?;
        return MaterialPageRoute(
          builder: (_) => Stats(userID: user?.uid ?? ''),
        );
      
      case '/stats/history':
        return MaterialPageRoute(
          builder: (_) => const History(),
        );
      case '/stats/controle':
        return MaterialPageRoute(
          builder: (_) => const Controle(),
        );
      
      case '/printing':
        final args = settings.arguments as Map<String, dynamic>?;
        final cart = args?['cart'] as List<dynamic>?;
        final total = args?['total'] as double? ?? 0.0;
        final clientName = args?['clientName'] as String? ?? 'Client';
        final userName = args?['userName'] as String? ?? 'Seller';
        final paid = args?['paid'] as double? ?? total;
        final debt = args?['debt'] as double? ?? 0.0;
        final oldDebt = args?['oldDebt'] as double? ?? 0.0;
        final newDebt = args?['newDebt'] as double? ?? 0.0;
        
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) {
              final bloc = PrintingBloc();
              if (cart != null && cart.isNotEmpty) {
                // Convert cart items to PrintingItem format
                final printingItems = cart.map((item) {
                  // Get the actual price used in the cart (could be custom price)
                  final actualPrice = (item.sellprice as double?) ?? 0.0;
                  final quantity = (item.soldQuantity as int?) ?? 0;
                  final lineTotal = actualPrice * quantity;
                  
                  return PrintingItem(
                    title: (item.title as String?) ?? '',
                    soldQuantity: quantity,
                    unitPrice: actualPrice,
                    lineTotal: lineTotal,
                  );
                }).toList();
                
                // Create PrintingCart with actual payment data
                final printingCart = PrintingCart(
                  items: printingItems,
                  total: total,
                  paid: paid,
                  rest: total - paid,
                  client: PrintingClient(
                    id: 'client_${DateTime.now().millisecondsSinceEpoch}',
                    name: clientName,
                    debt: debt,
                  ),
                  seller: PrintingUser(
                    id: 'seller_${DateTime.now().millisecondsSinceEpoch}',
                    name: userName,
                  ),
                  debt: debt,
                  oldDebt: oldDebt,
                  newDebt: newDebt,
                );
                
                bloc.add(LoadCartData(printingCart));
              }
              return bloc;
            },
            child: const Printing(),
          ),
        );
      
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text('Route not found'),
            ),
          ),
        );
    }
  }
} 
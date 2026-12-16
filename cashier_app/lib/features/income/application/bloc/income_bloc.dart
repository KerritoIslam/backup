import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:cashier/features/income/domain/repositories/income_repository.dart';
import 'package:cashier/features/income/domain/entities/purchase_entity.dart';
import 'package:cashier/features/core/domain/entities/item_entity.dart';

// Events
abstract class IncomeEvent extends Equatable {
  const IncomeEvent();
  @override
  List<Object?> get props => [];
}

class LoadAvailableItems extends IncomeEvent {}

class AddItemToCart extends IncomeEvent {
  final ItemEntity item;
  final int quantity;
  
  const AddItemToCart(this.item, this.quantity);
  
  @override
  List<Object?> get props => [item, quantity];
}

class RemoveItemFromCart extends IncomeEvent {
  final String itemId;
  
  const RemoveItemFromCart(this.itemId);
  
  @override
  List<Object?> get props => [itemId];
}

class UpdateCartItemQuantity extends IncomeEvent {
  final String itemId;
  final int quantity;
  
  const UpdateCartItemQuantity(this.itemId, this.quantity);
  
  @override
  List<Object?> get props => [itemId, quantity];
}

class CompletePurchase extends IncomeEvent {
  final String sellerName;
  final double totalAmount;
  final double receivedAmount;
  
  const CompletePurchase(this.sellerName, this.totalAmount, this.receivedAmount);
  
  @override
  List<Object?> get props => [sellerName, totalAmount, receivedAmount];
}

class ClearCart extends IncomeEvent {}

// States
abstract class IncomeState extends Equatable {
  const IncomeState();
  @override
  List<Object?> get props => [];
}

class IncomeInitial extends IncomeState {}

class IncomeLoading extends IncomeState {}

class IncomeLoaded extends IncomeState {
  final List<ItemEntity> availableItems;
  final List<CartItem> cartItems;
  final double totalAmount;
  
  const IncomeLoaded({
    required this.availableItems,
    required this.cartItems,
    required this.totalAmount,
  });
  
  @override
  List<Object?> get props => [availableItems, cartItems, totalAmount];
}

class IncomeError extends IncomeState {
  final String message;
  
  const IncomeError(this.message);
  
  @override
  List<Object?> get props => [message];
}

class PurchaseCompleted extends IncomeState {
  final String message;
  
  const PurchaseCompleted(this.message);
  
  @override
  List<Object?> get props => [message];
}

// Cart Item model
class CartItem {
  final ItemEntity item;
  final int quantity;
  
  CartItem(this.item, this.quantity);
  
  double get totalPrice => (item.sellprice ?? 0) * quantity;
  
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CartItem &&
          runtimeType == other.runtimeType &&
          item.id == other.item.id;
  
  @override
  int get hashCode => item.id.hashCode;
}

class IncomeBloc extends Bloc<IncomeEvent, IncomeState> {
  final IncomeRepository _repository;
  StreamSubscription<List<ItemEntity>>? _itemsSubscription;
  final List<CartItem> _cartItems = [];
  
  IncomeBloc(this._repository) : super(IncomeInitial()) {
    on<LoadAvailableItems>(_onLoadAvailableItems);
    on<AddItemToCart>(_onAddItemToCart);
    on<RemoveItemFromCart>(_onRemoveItemFromCart);
    on<UpdateCartItemQuantity>(_onUpdateCartItemQuantity);
    on<CompletePurchase>(_onCompletePurchase);
    on<ClearCart>(_onClearCart);
  }
  
  void _onLoadAvailableItems(LoadAvailableItems event, Emitter<IncomeState> emit) {
    emit(IncomeLoading());
    
    // For now, emit empty state since repository is not implemented
    emit(IncomeLoaded(
      availableItems: [],
      cartItems: List.from(_cartItems),
      totalAmount: _calculateTotal(),
    ));
  }
  
  void _onAddItemToCart(AddItemToCart event, Emitter<IncomeState> emit) {
    final existingIndex = _cartItems.indexWhere((item) => item.item.id == event.item.id);
    
    if (existingIndex >= 0) {
      _cartItems[existingIndex] = CartItem(event.item, _cartItems[existingIndex].quantity + event.quantity);
    } else {
      _cartItems.add(CartItem(event.item, event.quantity));
    }
    
    if (state is IncomeLoaded) {
      final currentState = state as IncomeLoaded;
      emit(IncomeLoaded(
        availableItems: currentState.availableItems,
        cartItems: List.from(_cartItems),
        totalAmount: _calculateTotal(),
      ));
    }
  }
  
  void _onRemoveItemFromCart(RemoveItemFromCart event, Emitter<IncomeState> emit) {
    _cartItems.removeWhere((item) => item.item.id == event.itemId);
    
    if (state is IncomeLoaded) {
      final currentState = state as IncomeLoaded;
      emit(IncomeLoaded(
        availableItems: currentState.availableItems,
        cartItems: List.from(_cartItems),
        totalAmount: _calculateTotal(),
      ));
    }
  }
  
  void _onUpdateCartItemQuantity(UpdateCartItemQuantity event, Emitter<IncomeState> emit) {
    final index = _cartItems.indexWhere((item) => item.item.id == event.itemId);
    if (index >= 0) {
      if (event.quantity <= 0) {
        _cartItems.removeAt(index);
      } else {
        _cartItems[index] = CartItem(_cartItems[index].item, event.quantity);
      }
    }
    
    if (state is IncomeLoaded) {
      final currentState = state as IncomeLoaded;
      emit(IncomeLoaded(
        availableItems: currentState.availableItems,
        cartItems: List.from(_cartItems),
        totalAmount: _calculateTotal(),
      ));
    }
  }
  
  Future<void> _onCompletePurchase(CompletePurchase event, Emitter<IncomeState> emit) async {
    try {
      // Create purchase entity
      final purchase = PurchaseEntity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sellerName: event.sellerName,
        items: _cartItems.map((cartItem) => cartItem.item).toList(),
        totalAmount: event.totalAmount,
        purchaseDate: DateTime.now(),
      );
      
      // TODO: Save purchase when repository is implemented
      // await _repository.savePurchase(purchase);
      
      // Clear cart
      _cartItems.clear();
      
      emit(const PurchaseCompleted('تم إتمام البيع بنجاح'));
    } catch (error) {
      emit(IncomeError(error.toString()));
    }
  }
  
  void _onClearCart(ClearCart event, Emitter<IncomeState> emit) {
    _cartItems.clear();
    
    if (state is IncomeLoaded) {
      final currentState = state as IncomeLoaded;
      emit(IncomeLoaded(
        availableItems: currentState.availableItems,
        cartItems: List.from(_cartItems),
        totalAmount: _calculateTotal(),
      ));
    }
  }
  
  double _calculateTotal() {
    return _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  }
  
  @override
  Future<void> close() {
    _itemsSubscription?.cancel();
    return super.close();
  }
} 
import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:cashier/features/clients/application/bloc/clients_event.dart';
import 'package:cashier/features/clients/application/bloc/clients_state.dart';
import 'package:cashier/features/clients/domain/repositories/clients_repository.dart';
import 'package:cashier/features/clients/domain/entities/client_entity.dart';

class ClientsBloc extends Bloc<ClientsEvent, ClientsState> {
  final ClientsRepository _repository;
  StreamSubscription<List<ClientEntity>>? _clientsSubscription;

  ClientsBloc(this._repository) : super(ClientsInitial()) {
    on<LoadClients>(_onLoadClients);
    on<AddClient>(_onAddClient);
    on<UpdateClient>(_onUpdateClient);
    on<DeleteClient>(_onDeleteClient);
    on<ClientsChanged>((event, emit) {
      emit(ClientsLoaded(event.clients));
    });
    on<ClientsErrorOccurred>((event, emit) {
      emit(ClientsError(event.message));
    });
  }

  void _onLoadClients(LoadClients event, Emitter<ClientsState> emit) {
    print('ClientsBloc: LoadClients event received');
    
    emit(ClientsLoading());
    print('ClientsBloc: Emitted ClientsLoading state');

    try {
      print('ClientsBloc: Setting up clients stream subscription');
      _clientsSubscription?.cancel();
      
      _clientsSubscription = _repository.getClients().listen(
        (clients) {
          print('ClientsBloc: Received ${clients.length} clients from repository');
          add(ClientsChanged(clients));
        },
        onError: (error) {
          print('ClientsBloc: Error in clients stream: $error');
          add(ClientsErrorOccurred(error.toString()));
        },
      );
      
      print('ClientsBloc: Stream subscription set up successfully');
    } catch (e) {
      print('ClientsBloc: Error setting up stream: $e');
      emit(ClientsError(e.toString()));
    }
  }

  Future<void> _onAddClient(AddClient event, Emitter<ClientsState> emit) async {
    try {
      await _repository.addClient(event.client);
      emit(const ClientOperationSuccess('تم إضافة الزبون بنجاح'));
    } catch (error) {
      emit(ClientsError(error.toString()));
    }
  }

  Future<void> _onUpdateClient(UpdateClient event, Emitter<ClientsState> emit) async {
    try {
      await _repository.updateClient(event.client);
      emit(const ClientOperationSuccess('تم تحديث الزبون بنجاح'));
    } catch (error) {
      emit(ClientsError(error.toString()));
    }
  }

  Future<void> _onDeleteClient(DeleteClient event, Emitter<ClientsState> emit) async {
    try {
      await _repository.deleteClient(event.id);
      emit(const ClientOperationSuccess('تم حذف الزبون بنجاح'));
    } catch (error) {
      emit(ClientsError(error.toString()));
    }
  }

  @override
  Future<void> close() {
    _clientsSubscription?.cancel();
    return super.close();
  }
} 
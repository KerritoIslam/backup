import 'package:flutter_bloc/flutter_bloc.dart';

/// Global loading state management
class LoadingCubit extends Cubit<bool> {
  LoadingCubit() : super(false);

  void show() => emit(true);
  void hide() => emit(false);
  void toggle() => emit(!state);

  bool get isLoading => state;
}

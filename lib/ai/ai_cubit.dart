

import 'package:flutter_bloc/flutter_bloc.dart';

import 'ai_service.dart';

class AiState {
  final String? response;
  final bool loading;

  AiState({this.response, this.loading = false});

  AiState copyWith({String? response, bool? loading}) {
    return AiState(
      response: response ?? this.response,
      loading: loading ?? this.loading,
    );
  }
}

class AiCubit extends Cubit<AiState> {
  final AiService service;

  AiCubit(this.service) : super(AiState());

  Future<void> generate(String prompt) async {
    emit(state.copyWith(loading: true));

    final result = await service.askAI(prompt);

    emit(state.copyWith(response: result, loading: false));
  }
}
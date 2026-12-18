import 'dart:async';

import 'package:http/http.dart' as http;

import '../services/api_service.dart';

String describeError(Object error) => switch (error) {
      ApiException(:final message) => message,
      TimeoutException() => 'Сервер не отвечает. Попробуйте ещё раз.',
      http.ClientException() => 'Нет подключения к интернету.',
      FormatException() || TypeError() =>
        'Сервер прислал некорректные данные. Попробуйте позже.',
      _ => 'Что-то пошло не так. Попробуйте ещё раз.',
    };

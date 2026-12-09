import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart' as intl_data;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/app_config.dart';
import 'core/mock_controls.dart';
import 'features/notices/data/mock_notices_adapter.dart';
import 'features/notices/data/notice_repository_impl.dart';
import 'features/notices/data/read_state_storage.dart';
import 'features/notices/presentation/controllers/notices_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await intl_data.initializeDateFormatting();

  final preferences = await SharedPreferences.getInstance();
  final controls = MockControls();
  final rawFixture = await rootBundle.loadString('assets/mock/notices.json');
  final fixture = jsonDecode(rawFixture) as Map<String, dynamic>;
  final seed = (fixture['notices'] as List<dynamic>)
      .map((item) => Map<String, dynamic>.from(item as Map))
      .toList();

  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://notice101.mock',
      connectTimeout: AppConfig.dioConnectTimeout,
      receiveTimeout: AppConfig.dioReceiveTimeout,
      sendTimeout: AppConfig.dioReceiveTimeout,
      responseType: ResponseType.json,
    ),
  );
  dio.httpClientAdapter = MockNoticesAdapter(
    seedNotices: seed,
    controls: controls,
    connectivity: Connectivity(),
  );

  final repository = NoticeRepositoryImpl(
    dio: dio,
    storage: ReadStateStorage(preferences),
  );

  runApp(
    ProviderScope(
      // A fail-once demo must reach the Error state instead of being retried silently.
      retry: (retryCount, error) => null,
      overrides: [
        noticeRepositoryProvider.overrideWithValue(repository),
        mockControlsProvider.overrideWithValue(controls),
      ],
      child: EasyLocalization(
        supportedLocales: const <Locale>[Locale('en'), Locale('bn')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        useFallbackTranslations: true,
        child: const Notice101App(),
      ),
    ),
  );
}

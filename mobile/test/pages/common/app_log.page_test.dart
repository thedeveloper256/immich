import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:immich_mobile/constants/locales.dart';
import 'package:immich_mobile/domain/models/config/app_config.dart';
import 'package:immich_mobile/domain/models/log.model.dart';
import 'package:immich_mobile/domain/models/settings_key.dart';
import 'package:immich_mobile/domain/services/log.service.dart';
import 'package:immich_mobile/generated/codegen_loader.g.dart';
import 'package:immich_mobile/pages/common/app_log.page.dart';
import 'package:immich_mobile/utils/locale_helpers.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:logging/logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../infrastructure/repository.mock.dart';

void main() {
  late LogService logService;

  setUp(() async {
    // The app awaits this in main.dart (initApp) before any widget builds.
    await initializeDateFormatting();

    final logRepository = MockLogRepository();
    final settingsRepository = MockSettingsRepository();

    registerFallbackValue(LogMessage(message: 'fallback', level: LogLevel.info, createdAt: DateTime(0)));
    registerFallbackValue(LogLevel.info);

    when(() => logRepository.truncate(limit: any(named: 'limit'))).thenAnswer((_) async => {});
    when(() => settingsRepository.appConfig).thenReturn(const AppConfig(logLevel: LogLevel.fine));
    when(() => settingsRepository.write<LogLevel, LogLevel>(SettingsKey.logLevel, any())).thenAnswer((_) async {});
    when(() => logRepository.getAll()).thenAnswer((_) async => []);
    when(() => logRepository.insert(any())).thenAnswer((_) async => true);
    when(() => logRepository.insertAll(any())).thenAnswer((_) async => true);

    logService = await LogService.init(logRepository: logRepository, settingsRepository: settingsRepository);

    // Simulate the app running on a device whose language is Māori, exactly as
    // the app does in main.dart (didChangeDependencies).
    Intl.defaultLocale = intlSupportedLocaleTag(const Locale('mi'));

    // Seed one log message so the list tile with the timestamp DateFormat is built.
    Logger.root.info('A log message on a Māori device');
  });

  tearDown(() async {
    await logService.dispose();
    Intl.defaultLocale = null;
  });

  testWidgets('renders the log page under the Māori locale without throwing', (tester) async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: locales.values.toList(),
        path: translationsPath,
        startLocale: const Locale('mi'),
        fallbackLocale: locales.values.first,
        saveLocale: false,
        useFallbackTranslations: true,
        assetLoader: const CodegenLoader(),
        child: ProviderScope(
          child: Builder(
            builder: (context) => MaterialApp(
              debugShowCheckedModeBanner: false,
              localizationsDelegates: context.localizationDelegates,
              supportedLocales: context.supportedLocales,
              // main.dart maps the app locale to one the Flutter framework can
              // localize, so MaterialLocalizations is provided even for `mi`.
              locale: flutterSupportedLocale(context.locale),
              home: const AppLogPage(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The page builds, displays the seeded log message with a formatted
    // timestamp, and no exception (e.g. `Invalid locale "mi"`) was thrown.
    expect(find.byType(AppLogPage), findsOneWidget);
    expect(find.textContaining('A log message on a Māori device'), findsOneWidget);
    expect(find.textContaining('at '), findsOneWidget); // the DateFormat timestamp subtitle rendered
    expect(tester.takeException(), isNull);
  });
}

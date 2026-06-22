import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'OpenRouter IA'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Consulta una IA gratuita con parámetros avanzados.'**
  String get appSubtitle;

  /// No description provided for @languageLabel.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get languageLabel;

  /// No description provided for @spanish.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get spanish;

  /// No description provided for @english.
  ///
  /// In es, this message translates to:
  /// **'Inglés'**
  String get english;

  /// No description provided for @apiKeyLabel.
  ///
  /// In es, this message translates to:
  /// **'API Key de OpenRouter'**
  String get apiKeyLabel;

  /// No description provided for @apiKeyHint.
  ///
  /// In es, this message translates to:
  /// **'Pega tu clave aquí'**
  String get apiKeyHint;

  /// No description provided for @showApiKey.
  ///
  /// In es, this message translates to:
  /// **'Mostrar API Key'**
  String get showApiKey;

  /// No description provided for @hideApiKey.
  ///
  /// In es, this message translates to:
  /// **'Ocultar API Key'**
  String get hideApiKey;

  /// No description provided for @modelLabel.
  ///
  /// In es, this message translates to:
  /// **'Modelo de OpenRouter'**
  String get modelLabel;

  /// No description provided for @modelHint.
  ///
  /// In es, this message translates to:
  /// **'Ej: openrouter/free'**
  String get modelHint;

  /// No description provided for @modelRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa el modelo de OpenRouter para continuar.'**
  String get modelRequired;

  /// No description provided for @systemPromptLabel.
  ///
  /// In es, this message translates to:
  /// **'Prompt de sistema'**
  String get systemPromptLabel;

  /// No description provided for @systemPromptHint.
  ///
  /// In es, this message translates to:
  /// **'Define el rol o comportamiento de la IA'**
  String get systemPromptHint;

  /// No description provided for @defaultSystemPrompt.
  ///
  /// In es, this message translates to:
  /// **'Responde siempre en español, con claridad y usando Markdown cuando ayude.'**
  String get defaultSystemPrompt;

  /// No description provided for @promptLabel.
  ///
  /// In es, this message translates to:
  /// **'Prompt de usuario'**
  String get promptLabel;

  /// No description provided for @promptHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe lo que quieres preguntarle a la IA'**
  String get promptHint;

  /// No description provided for @defaultUserPrompt.
  ///
  /// In es, this message translates to:
  /// **'Explica brevemente qué es OpenRouter.'**
  String get defaultUserPrompt;

  /// No description provided for @advancedSettingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Parámetros avanzados'**
  String get advancedSettingsTitle;

  /// No description provided for @temperatureLabel.
  ///
  /// In es, this message translates to:
  /// **'Temperature'**
  String get temperatureLabel;

  /// No description provided for @topPLabel.
  ///
  /// In es, this message translates to:
  /// **'Top P'**
  String get topPLabel;

  /// No description provided for @topKLabel.
  ///
  /// In es, this message translates to:
  /// **'Top K'**
  String get topKLabel;

  /// No description provided for @maxTokensLabel.
  ///
  /// In es, this message translates to:
  /// **'Máximo de tokens'**
  String get maxTokensLabel;

  /// No description provided for @sendButton.
  ///
  /// In es, this message translates to:
  /// **'Enviar a IA'**
  String get sendButton;

  /// No description provided for @loadingMessage.
  ///
  /// In es, this message translates to:
  /// **'Generando respuesta...'**
  String get loadingMessage;

  /// No description provided for @responseTitle.
  ///
  /// In es, this message translates to:
  /// **'Respuesta'**
  String get responseTitle;

  /// No description provided for @emptyResponse.
  ///
  /// In es, this message translates to:
  /// **'La respuesta aparecerá aquí.'**
  String get emptyResponse;

  /// No description provided for @apiKeyRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu API Key para continuar.'**
  String get apiKeyRequired;

  /// No description provided for @promptRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe una pregunta o instrucción.'**
  String get promptRequired;

  /// No description provided for @networkError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo conectar con OpenRouter. Revisa tu conexión.'**
  String get networkError;

  /// No description provided for @invalidResponse.
  ///
  /// In es, this message translates to:
  /// **'OpenRouter respondió, pero no se encontró texto en la respuesta.'**
  String get invalidResponse;

  /// No description provided for @httpError.
  ///
  /// In es, this message translates to:
  /// **'OpenRouter devolvió un error ({statusCode}).'**
  String httpError(int statusCode);

  /// No description provided for @rateLimitError.
  ///
  /// In es, this message translates to:
  /// **'OpenRouter devolvió 429: se alcanzó el límite de uso. Espera unos minutos o prueba otro modelo gratuito.'**
  String get rateLimitError;

  /// No description provided for @modelInfoLabel.
  ///
  /// In es, this message translates to:
  /// **'Modelo actual'**
  String get modelInfoLabel;

  /// No description provided for @markdownInfo.
  ///
  /// In es, this message translates to:
  /// **'La respuesta se muestra con formato Markdown.'**
  String get markdownInfo;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

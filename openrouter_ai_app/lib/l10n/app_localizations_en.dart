// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'OpenRouter AI';

  @override
  String get appSubtitle => 'Ask a free AI model from a simple Flutter app.';

  @override
  String get languageLabel => 'Language';

  @override
  String get spanish => 'Spanish';

  @override
  String get english => 'English';

  @override
  String get apiKeyLabel => 'OpenRouter API Key';

  @override
  String get apiKeyHint => 'Paste your key here';

  @override
  String get showApiKey => 'Show API Key';

  @override
  String get hideApiKey => 'Hide API Key';

  @override
  String get promptLabel => 'Question or instruction';

  @override
  String get promptHint => 'Write what you want to ask the AI';

  @override
  String get sendButton => 'Send to AI';

  @override
  String get loadingMessage => 'Generating response...';

  @override
  String get responseTitle => 'Response';

  @override
  String get emptyResponse => 'The response will appear here.';

  @override
  String get apiKeyRequired => 'Enter your API Key to continue.';

  @override
  String get promptRequired => 'Write a question or instruction.';

  @override
  String get networkError =>
      'Could not connect to OpenRouter. Check your connection.';

  @override
  String get invalidResponse =>
      'OpenRouter replied, but no text was found in the response.';

  @override
  String httpError(int statusCode) {
    return 'OpenRouter returned an error ($statusCode).';
  }

  @override
  String get modelLabel => 'Free model';

  @override
  String get modelValue => 'openrouter/free';
}

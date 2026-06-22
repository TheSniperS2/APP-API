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
  String get appSubtitle => 'Ask a free AI model with advanced parameters.';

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
  String get modelLabel => 'OpenRouter model';

  @override
  String get modelHint => 'Example: openrouter/free';

  @override
  String get modelRequired => 'Enter the OpenRouter model to continue.';

  @override
  String get systemPromptLabel => 'System prompt';

  @override
  String get systemPromptHint => 'Define the AI role or behavior';

  @override
  String get defaultSystemPrompt =>
      'Always answer in English, clearly, and use Markdown when helpful.';

  @override
  String get promptLabel => 'User prompt';

  @override
  String get promptHint => 'Write what you want to ask the AI';

  @override
  String get defaultUserPrompt => 'Briefly explain what OpenRouter is.';

  @override
  String get advancedSettingsTitle => 'Advanced parameters';

  @override
  String get temperatureLabel => 'Temperature';

  @override
  String get topPLabel => 'Top P';

  @override
  String get topKLabel => 'Top K';

  @override
  String get maxTokensLabel => 'Max tokens';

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
  String get rateLimitError =>
      'OpenRouter returned 429: the usage limit was reached. Wait a few minutes or try another free model.';

  @override
  String get modelInfoLabel => 'Current model';

  @override
  String get markdownInfo => 'The response is rendered as Markdown.';
}

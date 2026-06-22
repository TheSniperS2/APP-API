// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'OpenRouter IA';

  @override
  String get appSubtitle =>
      'Consulta una IA gratuita con parámetros avanzados.';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get spanish => 'Español';

  @override
  String get english => 'Inglés';

  @override
  String get apiKeyLabel => 'API Key de OpenRouter';

  @override
  String get apiKeyHint => 'Pega tu clave aquí';

  @override
  String get showApiKey => 'Mostrar API Key';

  @override
  String get hideApiKey => 'Ocultar API Key';

  @override
  String get modelLabel => 'Modelo de OpenRouter';

  @override
  String get modelHint => 'Ej: openrouter/free';

  @override
  String get modelRequired => 'Ingresa el modelo de OpenRouter para continuar.';

  @override
  String get systemPromptLabel => 'Prompt de sistema';

  @override
  String get systemPromptHint => 'Define el rol o comportamiento de la IA';

  @override
  String get defaultSystemPrompt =>
      'Responde siempre en español, con claridad y usando Markdown cuando ayude.';

  @override
  String get promptLabel => 'Prompt de usuario';

  @override
  String get promptHint => 'Escribe lo que quieres preguntarle a la IA';

  @override
  String get defaultUserPrompt => 'Explica brevemente qué es OpenRouter.';

  @override
  String get advancedSettingsTitle => 'Parámetros avanzados';

  @override
  String get temperatureLabel => 'Temperature';

  @override
  String get topPLabel => 'Top P';

  @override
  String get topKLabel => 'Top K';

  @override
  String get maxTokensLabel => 'Máximo de tokens';

  @override
  String get sendButton => 'Enviar a IA';

  @override
  String get loadingMessage => 'Generando respuesta...';

  @override
  String get responseTitle => 'Respuesta';

  @override
  String get emptyResponse => 'La respuesta aparecerá aquí.';

  @override
  String get apiKeyRequired => 'Ingresa tu API Key para continuar.';

  @override
  String get promptRequired => 'Escribe una pregunta o instrucción.';

  @override
  String get networkError =>
      'No se pudo conectar con OpenRouter. Revisa tu conexión.';

  @override
  String get invalidResponse =>
      'OpenRouter respondió, pero no se encontró texto en la respuesta.';

  @override
  String httpError(int statusCode) {
    return 'OpenRouter devolvió un error ($statusCode).';
  }

  @override
  String get rateLimitError =>
      'OpenRouter devolvió 429: se alcanzó el límite de uso. Espera unos minutos o prueba otro modelo gratuito.';

  @override
  String get modelInfoLabel => 'Modelo actual';

  @override
  String get markdownInfo => 'La respuesta se muestra con formato Markdown.';
}

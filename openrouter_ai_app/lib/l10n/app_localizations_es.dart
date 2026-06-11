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
      'Consulta una IA gratuita desde una app Flutter simple.';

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
  String get promptLabel => 'Pregunta o instrucción';

  @override
  String get promptHint => 'Escribe lo que quieres preguntarle a la IA';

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
  String get modelLabel => 'Modelo gratuito';

  @override
  String get modelValue => 'openrouter/free';
}

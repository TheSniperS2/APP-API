import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:openrouter_ai_app/l10n/app_localizations.dart';

void main() {
  runApp(const OpenRouterApp());
}

class OpenRouterApp extends StatefulWidget {
  const OpenRouterApp({super.key});

  @override
  State<OpenRouterApp> createState() => _OpenRouterAppState();
}

class _OpenRouterAppState extends State<OpenRouterApp> {
  Locale _locale = const Locale('es');

  void _setLocale(Locale locale) {
    setState(() => _locale = locale);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'OpenRouter AI',
      locale: _locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1D72E8),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      home: OpenRouterHome(
        locale: _locale,
        onLocaleChanged: _setLocale,
      ),
    );
  }
}

class OpenRouterHome extends StatefulWidget {
  const OpenRouterHome({
    super.key,
    required this.locale,
    required this.onLocaleChanged,
  });

  final Locale locale;
  final ValueChanged<Locale> onLocaleChanged;

  @override
  State<OpenRouterHome> createState() => _OpenRouterHomeState();
}

class _OpenRouterHomeState extends State<OpenRouterHome> {
  static const _model = 'openrouter/free';
  static final _endpoint = Uri.parse(
    'https://openrouter.ai/api/v1/chat/completions',
  );

  final _apiKeyController = TextEditingController();
  final _promptController = TextEditingController();

  bool _showApiKey = false;
  bool _isLoading = false;
  String? _answer;
  String? _error;

  @override
  void didUpdateWidget(covariant OpenRouterHome oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.locale != widget.locale) {
      _promptController.clear();
      setState(() {
        _answer = null;
        _error = null;
      });
    }
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _sendPrompt() async {
    final l10n = AppLocalizations.of(context)!;
    final apiKey = _apiKeyController.text.trim();
    final prompt = _promptController.text.trim();

    if (apiKey.isEmpty) {
      setState(() => _error = l10n.apiKeyRequired);
      return;
    }

    if (prompt.isEmpty) {
      setState(() => _error = l10n.promptRequired);
      return;
    }

    setState(() {
      _isLoading = true;
      _answer = null;
      _error = null;
    });

    try {
      final response = await http
          .post(
            _endpoint,
            headers: {
              'Authorization': 'Bearer $apiKey',
              'Content-Type': 'application/json',
              'HTTP-Referer': 'https://localhost',
              'X-Title': 'Flutter OpenRouter Activity',
            },
            body: jsonEncode({
              'model': _model,
              'messages': [
                {
                  'role': 'user',
                  'content': prompt,
                },
              ],
            }),
          )
          .timeout(const Duration(seconds: 45));

      if (!mounted) return;

      if (response.statusCode < 200 || response.statusCode >= 300) {
        setState(() => _error = l10n.httpError(response.statusCode));
        return;
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final choices = data['choices'] as List<dynamic>?;
      final message = choices?.isNotEmpty == true
          ? choices!.first['message'] as Map<String, dynamic>?
          : null;
      final content = message?['content'] as String?;

      setState(() {
        if (content == null || content.trim().isEmpty) {
          _error = l10n.invalidResponse;
        } else {
          _answer = content.trim();
        }
      });
    } on TimeoutException {
      if (mounted) {
        setState(() => _error = l10n.networkError);
      }
    } on FormatException {
      if (mounted) {
        setState(() => _error = l10n.invalidResponse);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = l10n.networkError);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 760;

            return Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFF7FBFF),
                    Color(0xFFEAF4EF),
                    Color(0xFFFDF8ED),
                  ],
                ),
              ),
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? 40 : 18,
                    vertical: 24,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 880),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFFDDE8F5)),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF11315F).withValues(
                              alpha: 0.10,
                            ),
                            blurRadius: 30,
                            offset: const Offset(0, 18),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(isWide ? 32 : 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _Header(
                              locale: widget.locale,
                              onLocaleChanged: widget.onLocaleChanged,
                            ),
                            const SizedBox(height: 28),
                            _InfoPill(
                              icon: Icons.auto_awesome,
                              label: l10n.modelLabel,
                              value: l10n.modelValue,
                            ),
                            const SizedBox(height: 20),
                            TextField(
                              controller: _apiKeyController,
                              obscureText: !_showApiKey,
                              enableSuggestions: false,
                              autocorrect: false,
                              decoration: InputDecoration(
                                labelText: l10n.apiKeyLabel,
                                hintText: l10n.apiKeyHint,
                                prefixIcon: const Icon(Icons.key),
                                suffixIcon: IconButton(
                                  tooltip: _showApiKey
                                      ? l10n.hideApiKey
                                      : l10n.showApiKey,
                                  onPressed: () {
                                    setState(() => _showApiKey = !_showApiKey);
                                  },
                                  icon: Icon(
                                    _showApiKey
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _promptController,
                              minLines: 4,
                              maxLines: 8,
                              textInputAction: TextInputAction.newline,
                              decoration: InputDecoration(
                                alignLabelWithHint: true,
                                labelText: l10n.promptLabel,
                                hintText: l10n.promptHint,
                                prefixIcon: const Padding(
                                  padding: EdgeInsets.only(bottom: 72),
                                  child: Icon(Icons.chat_bubble_outline),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            FilledButton.icon(
                              onPressed: _isLoading ? null : _sendPrompt,
                              icon: _isLoading
                                  ? const SizedBox.square(
                                      dimension: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.4,
                                      ),
                                    )
                                  : const Icon(Icons.send),
                              label: Text(
                                _isLoading
                                    ? l10n.loadingMessage
                                    : l10n.sendButton,
                              ),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(54),
                                textStyle: theme.textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(height: 22),
                            _ResponsePanel(
                              title: l10n.responseTitle,
                              emptyText: l10n.emptyResponse,
                              answer: _answer,
                              error: _error,
                              isLoading: _isLoading,
                              loadingText: l10n.loadingMessage,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.locale,
    required this.onLocaleChanged,
  });

  final Locale locale;
  final ValueChanged<Locale> onLocaleChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Wrap(
      spacing: 18,
      runSpacing: 18,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7F0FF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.psychology_alt,
                      color: Color(0xFF1D72E8),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      l10n.appTitle,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF10233F),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                l10n.appSubtitle,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: const Color(0xFF526070),
                ),
              ),
            ],
          ),
        ),
        SegmentedButton<Locale>(
          segments: [
            ButtonSegment(
              value: const Locale('es'),
              label: Text(l10n.spanish),
              icon: const Icon(Icons.translate),
            ),
            ButtonSegment(
              value: const Locale('en'),
              label: Text(l10n.english),
              icon: const Icon(Icons.language),
            ),
          ],
          selected: {locale},
          onSelectionChanged: (selection) {
            onLocaleChanged(selection.first);
          },
        ),
      ],
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F8F6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD2E8E0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFF0E7C66)),
          const SizedBox(width: 10),
          Flexible(
            child: Text.rich(
              TextSpan(
                text: '$label: ',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF526070),
                ),
                children: [
                  TextSpan(
                    text: value,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF17372F),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResponsePanel extends StatelessWidget {
  const _ResponsePanel({
    required this.title,
    required this.emptyText,
    required this.answer,
    required this.error,
    required this.isLoading,
    required this.loadingText,
  });

  final String title;
  final String emptyText;
  final String? answer;
  final String? error;
  final bool isLoading;
  final String loadingText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasError = error != null;
    final text = hasError
        ? error!
        : isLoading
            ? loadingText
            : answer ?? emptyText;

    return Container(
      constraints: const BoxConstraints(minHeight: 170),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: hasError ? const Color(0xFFFFF3F1) : const Color(0xFFF8FAFD),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: hasError ? const Color(0xFFFFC8BE) : const Color(0xFFDDE8F5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                hasError ? Icons.error_outline : Icons.article_outlined,
                color: hasError
                    ? const Color(0xFFB42318)
                    : const Color(0xFF1D72E8),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF10233F),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SelectableText(
            text,
            style: theme.textTheme.bodyLarge?.copyWith(
              height: 1.45,
              color: hasError
                  ? const Color(0xFF7A271A)
                  : answer == null && !isLoading
                      ? const Color(0xFF718096)
                      : const Color(0xFF263548),
            ),
          ),
        ],
      ),
    );
  }
}

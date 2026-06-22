import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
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
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      home: OpenRouterHome(locale: _locale, onLocaleChanged: _setLocale),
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
  static const _defaultApiKey = String.fromEnvironment('OPENROUTER_API_KEY');
  static const _defaultModel = 'openrouter/free';
  static final _endpoint = Uri.parse(
    'https://openrouter.ai/api/v1/chat/completions',
  );

  final _apiKeyController = TextEditingController(text: _defaultApiKey);
  final _modelController = TextEditingController(text: _defaultModel);
  final _systemPromptController = TextEditingController();
  final _promptController = TextEditingController();

  bool _showApiKey = false;
  bool _isLoading = false;
  bool _systemPromptWasEdited = false;
  bool _promptWasEdited = false;
  String? _answer;
  String? _error;

  double _temperature = 1.0;
  double _topP = 1.0;
  int _topK = 0;
  int _maxTokens = 512;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _applyLocalizedDefaults(force: false);
  }

  @override
  void didUpdateWidget(covariant OpenRouterHome oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.locale != widget.locale) {
      _applyLocalizedDefaults(force: true);
      setState(() {
        _answer = null;
        _error = null;
      });
    }
  }

  void _applyLocalizedDefaults({required bool force}) {
    final l10n = AppLocalizations.of(context)!;

    if (force ||
        (!_systemPromptWasEdited && _systemPromptController.text.isEmpty)) {
      _systemPromptController.text = l10n.defaultSystemPrompt;
      _systemPromptWasEdited = false;
    }

    if (force || (!_promptWasEdited && _promptController.text.isEmpty)) {
      _promptController.text = l10n.defaultUserPrompt;
      _promptWasEdited = false;
    }
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _modelController.dispose();
    _systemPromptController.dispose();
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _sendPrompt() async {
    FocusScope.of(context).unfocus();

    final l10n = AppLocalizations.of(context)!;
    final apiKey = _apiKeyController.text.trim();
    final model = _modelController.text.trim();
    final systemPrompt = _systemPromptController.text.trim();
    final prompt = _promptController.text.trim();

    if (apiKey.isEmpty) {
      setState(() => _error = l10n.apiKeyRequired);
      return;
    }

    if (model.isEmpty) {
      setState(() => _error = l10n.modelRequired);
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

    final messages = <Map<String, String>>[
      if (systemPrompt.isNotEmpty) {'role': 'system', 'content': systemPrompt},
      {'role': 'user', 'content': prompt},
    ];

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
              'model': model,
              'messages': messages,
              'temperature': _temperature,
              'top_p': _topP,
              'top_k': _topK,
              'max_tokens': _maxTokens,
            }),
          )
          .timeout(const Duration(seconds: 45));

      if (!mounted) return;

      if (response.statusCode < 200 || response.statusCode >= 300) {
        setState(() {
          _error = response.statusCode == 429
              ? l10n.rateLimitError
              : l10n.httpError(response.statusCode);
        });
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

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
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
                      constraints: const BoxConstraints(maxWidth: 940),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.90),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: const Color(0xFFDDE8F5)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFF11315F,
                              ).withValues(alpha: 0.10),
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
                              const SizedBox(height: 24),
                              _InfoPill(
                                icon: Icons.auto_awesome,
                                label: l10n.modelInfoLabel,
                                value: _modelController.text.trim().isEmpty
                                    ? _defaultModel
                                    : _modelController.text.trim(),
                              ),
                              const SizedBox(height: 18),
                              _ResponsiveFields(
                                isWide: isWide,
                                children: [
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
                                          setState(() {
                                            _showApiKey = !_showApiKey;
                                          });
                                        },
                                        icon: Icon(
                                          _showApiKey
                                              ? Icons.visibility_off
                                              : Icons.visibility,
                                        ),
                                      ),
                                    ),
                                  ),
                                  TextField(
                                    controller: _modelController,
                                    onChanged: (_) => setState(() {}),
                                    decoration: InputDecoration(
                                      labelText: l10n.modelLabel,
                                      hintText: l10n.modelHint,
                                      prefixIcon: const Icon(Icons.memory),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: _systemPromptController,
                                onChanged: (_) {
                                  _systemPromptWasEdited = true;
                                },
                                minLines: 2,
                                maxLines: 4,
                                textInputAction: TextInputAction.newline,
                                decoration: InputDecoration(
                                  alignLabelWithHint: true,
                                  labelText: l10n.systemPromptLabel,
                                  hintText: l10n.systemPromptHint,
                                  prefixIcon: const Padding(
                                    padding: EdgeInsets.only(bottom: 34),
                                    child: Icon(Icons.tune),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: _promptController,
                                onChanged: (_) {
                                  _promptWasEdited = true;
                                },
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
                              _AdvancedSettings(
                                title: l10n.advancedSettingsTitle,
                                temperatureLabel: l10n.temperatureLabel,
                                topPLabel: l10n.topPLabel,
                                topKLabel: l10n.topKLabel,
                                maxTokensLabel: l10n.maxTokensLabel,
                                temperature: _temperature,
                                topP: _topP,
                                topK: _topK,
                                maxTokens: _maxTokens,
                                onTemperatureChanged: (value) {
                                  setState(() => _temperature = value);
                                },
                                onTopPChanged: (value) {
                                  setState(() => _topP = value);
                                },
                                onTopKChanged: (value) {
                                  setState(() => _topK = value);
                                },
                                onMaxTokensChanged: (value) {
                                  setState(() => _maxTokens = value);
                                },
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
                                markdownInfo: l10n.markdownInfo,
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
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.locale, required this.onLocaleChanged});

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
          constraints: const BoxConstraints(maxWidth: 560),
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

class _ResponsiveFields extends StatelessWidget {
  const _ResponsiveFields({required this.isWide, required this.children});

  final bool isWide;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (!isWide) {
      return Column(
        children: [
          for (final child in children) ...[
            child,
            if (child != children.last) const SizedBox(height: 16),
          ],
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final child in children) ...[
          Expanded(child: child),
          if (child != children.last) const SizedBox(width: 16),
        ],
      ],
    );
  }
}

class _AdvancedSettings extends StatelessWidget {
  const _AdvancedSettings({
    required this.title,
    required this.temperatureLabel,
    required this.topPLabel,
    required this.topKLabel,
    required this.maxTokensLabel,
    required this.temperature,
    required this.topP,
    required this.topK,
    required this.maxTokens,
    required this.onTemperatureChanged,
    required this.onTopPChanged,
    required this.onTopKChanged,
    required this.onMaxTokensChanged,
  });

  final String title;
  final String temperatureLabel;
  final String topPLabel;
  final String topKLabel;
  final String maxTokensLabel;
  final double temperature;
  final double topP;
  final int topK;
  final int maxTokens;
  final ValueChanged<double> onTemperatureChanged;
  final ValueChanged<double> onTopPChanged;
  final ValueChanged<int> onTopKChanged;
  final ValueChanged<int> onMaxTokensChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFD),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE8F5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.settings_suggest, color: Color(0xFF1D72E8)),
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
            _DoubleParameterControl(
              label: temperatureLabel,
              value: temperature,
              min: 0,
              max: 2,
              divisions: 20,
              onChanged: onTemperatureChanged,
            ),
            _DoubleParameterControl(
              label: topPLabel,
              value: topP,
              min: 0,
              max: 1,
              divisions: 20,
              onChanged: onTopPChanged,
            ),
            _IntParameterControl(
              label: topKLabel,
              value: topK,
              min: 0,
              max: 100,
              divisions: 100,
              onChanged: onTopKChanged,
            ),
            _IntParameterControl(
              label: maxTokensLabel,
              value: maxTokens,
              min: 64,
              max: 4096,
              divisions: 63,
              onChanged: onMaxTokensChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _DoubleParameterControl extends StatefulWidget {
  const _DoubleParameterControl({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  State<_DoubleParameterControl> createState() =>
      _DoubleParameterControlState();
}

class _DoubleParameterControlState extends State<_DoubleParameterControl> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value.toStringAsFixed(2));
  }

  @override
  void didUpdateWidget(covariant _DoubleParameterControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value &&
        _controller.text != widget.value.toStringAsFixed(2)) {
      _controller.text = widget.value.toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(String text) {
    final parsed = double.tryParse(text.replaceAll(',', '.'));
    if (parsed == null) {
      _controller.text = widget.value.toStringAsFixed(2);
      return;
    }
    widget.onChanged(parsed.clamp(widget.min, widget.max).toDouble());
  }

  @override
  Widget build(BuildContext context) {
    return _ParameterRow(
      label: widget.label,
      slider: Slider(
        value: widget.value,
        min: widget.min,
        max: widget.max,
        divisions: widget.divisions,
        label: widget.value.toStringAsFixed(2),
        onChanged: widget.onChanged,
      ),
      field: TextField(
        controller: _controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textAlign: TextAlign.center,
        decoration: const InputDecoration(isDense: true),
        onSubmitted: _submit,
        onTapOutside: (_) => _submit(_controller.text),
      ),
    );
  }
}

class _IntParameterControl extends StatefulWidget {
  const _IntParameterControl({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final int divisions;
  final ValueChanged<int> onChanged;

  @override
  State<_IntParameterControl> createState() => _IntParameterControlState();
}

class _IntParameterControlState extends State<_IntParameterControl> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value.toString());
  }

  @override
  void didUpdateWidget(covariant _IntParameterControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    final value = widget.value.toString();
    if (oldWidget.value != widget.value && _controller.text != value) {
      _controller.text = value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(String text) {
    final parsed = int.tryParse(text);
    if (parsed == null) {
      _controller.text = widget.value.toString();
      return;
    }
    widget.onChanged(parsed.clamp(widget.min, widget.max));
  }

  @override
  Widget build(BuildContext context) {
    return _ParameterRow(
      label: widget.label,
      slider: Slider(
        value: widget.value.toDouble(),
        min: widget.min.toDouble(),
        max: widget.max.toDouble(),
        divisions: widget.divisions,
        label: widget.value.toString(),
        onChanged: (value) => widget.onChanged(value.round()),
      ),
      field: TextField(
        controller: _controller,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        decoration: const InputDecoration(isDense: true),
        onSubmitted: _submit,
        onTapOutside: (_) => _submit(_controller.text),
      ),
    );
  }
}

class _ParameterRow extends StatelessWidget {
  const _ParameterRow({
    required this.label,
    required this.slider,
    required this.field,
  });

  final String label;
  final Widget slider;
  final Widget field;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 620;
          final labelWidget = SizedBox(
            width: isNarrow ? double.infinity : 150,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF526070),
                fontWeight: FontWeight.w700,
              ),
            ),
          );
          final fieldWidget = SizedBox(width: 96, child: field);

          if (isNarrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                labelWidget,
                Row(
                  children: [
                    Expanded(child: slider),
                    const SizedBox(width: 10),
                    fieldWidget,
                  ],
                ),
              ],
            );
          }

          return Row(
            children: [
              labelWidget,
              Expanded(child: slider),
              const SizedBox(width: 10),
              fieldWidget,
            ],
          );
        },
      ),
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
        borderRadius: BorderRadius.circular(14),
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
    required this.markdownInfo,
  });

  final String title;
  final String emptyText;
  final String? answer;
  final String? error;
  final bool isLoading;
  final String loadingText;
  final String markdownInfo;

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
        borderRadius: BorderRadius.circular(18),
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
          const SizedBox(height: 6),
          Text(
            markdownInfo,
            style: theme.textTheme.bodySmall?.copyWith(
              color: const Color(0xFF718096),
            ),
          ),
          const SizedBox(height: 12),
          if (hasError || answer == null)
            SelectableText(
              text,
              style: theme.textTheme.bodyLarge?.copyWith(
                height: 1.45,
                color: hasError
                    ? const Color(0xFF7A271A)
                    : isLoading
                    ? const Color(0xFF263548)
                    : const Color(0xFF718096),
              ),
            )
          else
            MarkdownBody(
              data: text,
              selectable: true,
              styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
                p: theme.textTheme.bodyLarge?.copyWith(
                  height: 1.45,
                  color: const Color(0xFF263548),
                ),
                code: theme.textTheme.bodyMedium?.copyWith(
                  fontFamily: 'monospace',
                  backgroundColor: const Color(0xFFEFF4FA),
                ),
                codeblockDecoration: BoxDecoration(
                  color: const Color(0xFFEFF4FA),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'aksara_converter.dart';

void main() => runApp(const AksaraJawaApp());

/// Palette: lontar palm-leaf paper, wedelan indigo ink, one kencana gold accent.
class _Ink {
  const _Ink({
    required this.paper,
    required this.band,
    required this.ink,
    required this.muted,
    required this.rule,
    required this.gold,
  });

  final Color paper;
  final Color band;
  final Color ink;
  final Color muted;
  final Color rule;
  final Color gold;

  // Contrast ratios checked against paper/band (WCAG AA):
  // light: muted 5.35/4.65, rule 3.03, gold 5.07; dark: muted 6.15/5.24, rule 3.03.
  static const light = _Ink(
    paper: Color(0xFFECE5D3),
    band: Color(0xFFE1D6BA),
    ink: Color(0xFF1F2A44),
    muted: Color(0xFF625B4D),
    rule: Color(0xFF8C826B),
    gold: Color(0xFF7A5A0E),
  );
  static const dark = _Ink(
    paper: Color(0xFF1B1D24),
    band: Color(0xFF262A34),
    ink: Color(0xFFE9E2CE),
    muted: Color(0xFFA39C88),
    rule: Color(0xFF6E6857),
    gold: Color(0xFFD2AE5A),
  );

  static _Ink of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

// Bundled first so Aksara Jawa looks the same everywhere; system fonts are backups.
const _javaneseFonts = ['NotoSansJavanese', 'Noto Serif Javanese', 'Noto Sans Javanese', 'Javanese Text'];

TextStyle _text({
  required double size,
  required Color color,
  FontWeight weight = FontWeight.w400,
  double height = 1.5,
  FontStyle style = FontStyle.normal,
}) =>
    TextStyle(
      fontFamily: 'Noto Serif',
      fontFamilyFallback: ['Georgia', 'Times New Roman', ..._javaneseFonts],
      fontSize: size,
      color: color,
      fontWeight: weight,
      height: height,
      fontStyle: style,
    );

ButtonStyle _buttonStyle(
  _Ink c, {
  FontWeight weight = FontWeight.w400,
  FontStyle style = FontStyle.normal,
}) =>
    TextButton.styleFrom(
      foregroundColor: c.ink,
      textStyle: _text(size: 15, color: c.ink, weight: weight, style: style),
      minimumSize: const Size(48, 44),
      // Web/desktop default to compact density, which shrinks buttons to 36px;
      // pin standard density so every target stays at least 44px tall.
      visualDensity: VisualDensity.standard,
      tapTargetSize: MaterialTapTargetSize.padded,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );

ThemeData _theme(Brightness brightness) {
  final c = brightness == Brightness.dark ? _Ink.dark : _Ink.light;
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(seedColor: c.gold, brightness: brightness, surface: c.paper),
    scaffoldBackgroundColor: c.paper,
  );
}

class AksaraJawaApp extends StatelessWidget {
  const AksaraJawaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // MaterialApp pushes this title to document.title on the web.
      title: 'Aksara Jawa — Konverter Latin ↔ Aksara Jawa',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: const ConverterPage(),
    );
  }
}

const _baseKeys = <(String, String)>[
  ('ꦲ', 'ha'), ('ꦤ', 'na'), ('ꦕ', 'ca'), ('ꦫ', 'ra'), ('ꦏ', 'ka'),
  ('ꦢ', 'da'), ('ꦠ', 'ta'), ('ꦱ', 'sa'), ('ꦮ', 'wa'), ('ꦭ', 'la'),
  ('ꦥ', 'pa'), ('ꦝ', 'dha'), ('ꦗ', 'ja'), ('ꦪ', 'ya'), ('ꦚ', 'nya'),
  ('ꦩ', 'ma'), ('ꦒ', 'ga'), ('ꦧ', 'ba'), ('ꦛ', 'tha'), ('ꦔ', 'nga'),
];
const _signKeys = <(String, String)>[
  ('ꦶ', 'wulu'), ('ꦸ', 'suku'), ('ꦼ', 'pepet'), ('ꦺ', 'taling'), ('ꦴ', 'tarung'),
  ('꧀', 'pangkon'), ('ꦁ', 'cecak'), ('ꦂ', 'layar'), ('ꦃ', 'wignyan'), ('ꦿ', 'cakra'),
  ('ꦾ', 'pengkal'),
];
const _examples = <String>['hanacaraka', 'sugeng enjang', 'aku tresno'];

class ConverterPage extends StatefulWidget {
  const ConverterPage({super.key});

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final _controller = TextEditingController();
  bool _toAksara = true;
  bool _murda = false;
  bool _keyboard = false;

  String get _output {
    final text = _controller.text;
    if (text.trim().isEmpty) return '';
    return _toAksara ? latinToAksara(text, useMurda: _murda) : aksaraToLatin(text);
  }

  void _insert(String s) {
    HapticFeedback.selectionClick();
    final text = _controller.text;
    final sel = _controller.selection;
    final a = sel.isValid ? sel.start.clamp(0, text.length) : text.length;
    final b = sel.isValid ? sel.end.clamp(0, text.length) : text.length;
    final start = a <= b ? a : b;
    final end = a <= b ? b : a;
    _controller.value = TextEditingValue(
      text: text.replaceRange(start, end, s),
      selection: TextSelection.collapsed(offset: start + s.length),
    );
    setState(() {});
  }

  void _backspace() {
    final text = _controller.text;
    if (text.isEmpty) return;
    final sel = _controller.selection;
    final a = sel.isValid ? sel.start.clamp(0, text.length) : text.length;
    final b = sel.isValid ? sel.end.clamp(0, text.length) : text.length;
    var start = a <= b ? a : b;
    final end = a <= b ? b : a;
    if (start == end && start > 0) {
      // Hapus satu code point utuh; jangan memutus pasangan surrogate (emoji).
      start -= 1;
      if (start > 0) {
        final unit = text.codeUnitAt(start);
        final prev = text.codeUnitAt(start - 1);
        if (unit >= 0xDC00 && unit <= 0xDFFF && prev >= 0xD800 && prev <= 0xDBFF) {
          start -= 1;
        }
      }
    }
    _controller.value = TextEditingValue(
      text: text.replaceRange(start, end, ''),
      selection: TextSelection.collapsed(offset: start),
    );
    setState(() {});
  }

  void _showSnack(String message, {bool isError = false}) {
    final c = _Ink.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 720;
    const errorBg = Color(0xFF7A2E1E);
    const errorFg = Color(0xFFFDF6E7);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: _text(
              size: 14,
              color: isError ? errorFg : c.paper,
              weight: FontWeight.w500,
              height: 1.4,
            ),
          ),
          backgroundColor: isError ? errorBg : c.ink,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          width: wide ? 420 : null,
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
  }

  Future<void> _copy() async {
    final text = _output;
    if (text.isEmpty) return;
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } catch (_) {
      if (!mounted) return;
      _showSnack('Gagal menyalin. Salin manual dari kotak hasil.', isError: true);
      return;
    }
    if (!mounted) return;
    _showSnack('Teks disalin');
  }

  void _setMode(bool toAksara) {
    if (_toAksara == toAksara) return;
    // Lepas fokus dulu supaya input tersembunyi di web tidak menyimpan teks lama.
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _toAksara = toAksara;
      _controller.clear();
    });
  }

  void _useExample(String example) => setState(() {
        _toAksara = true;
        _controller.value = TextEditingValue(
          text: example,
          selection: TextSelection.collapsed(offset: example.length),
        );
      });

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _Ink.of(context);
    final output = _output;
    final input = _controller.text;
    final hasInput = input.isNotEmpty;
    final charCount = input.runes.length;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 48),
              children: [
                Semantics(
                  header: true,
                  child: Row(
                    children: [
                      ExcludeSemantics(
                        child: Text(
                          'ꦄ',
                          style: _text(size: 34, color: c.gold, weight: FontWeight.w600, height: 1.2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          'Aksara Jawa',
                          style: _text(size: 28, color: c.ink, weight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tulis, konversi, dan salin teks dengan keyboard aksara.',
                  style: _text(size: 16, color: c.muted, style: FontStyle.italic),
                ),
                const SizedBox(height: 28),
                _ModeTabs(toAksara: _toAksara, onChanged: _setMode),
                const SizedBox(height: 20),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 2,
                  children: [
                    Text(_toAksara ? 'Teks Latin' : 'Aksara Jawa', style: _text(size: 14, color: c.muted)),
                    if (_toAksara)
                      Text('e = pepet · é = taling', style: _text(size: 12, color: c.muted)),
                  ],
                ),
                Semantics(
                  label: _toAksara ? 'Input teks Latin' : 'Input Aksara Jawa',
                  child: TextField(
                    controller: _controller,
                    minLines: 3,
                    maxLines: 6,
                    cursorColor: c.gold,
                    style: _toAksara
                        ? _text(size: 22, color: c.ink, height: 1.6)
                        : _text(size: 30, color: c.ink, height: 1.7),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: _toAksara
                          ? 'Ketik teks Latin di sini...'
                          : 'Ketik atau tempel Aksara Jawa di sini...',
                      hintStyle: _text(size: 18, color: c.muted, style: FontStyle.italic),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      border: UnderlineInputBorder(borderSide: BorderSide(color: c.rule)),
                      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: c.rule)),
                      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: c.gold, width: 2)),
                    ),
                  ),
                ),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  children: [
                    Text('$charCount karakter', style: _text(size: 13, color: c.muted)),
                    if (hasInput)
                      TextButton(
                        onPressed: () => setState(_controller.clear),
                        style: _buttonStyle(c),
                        child: const Text('Hapus teks'),
                      ),
                  ],
                ),
                Wrap(
                  spacing: 4,
                  children: [
                    for (final ex in _examples)
                      TextButton(
                        onPressed: () => _useExample(ex),
                        style: _buttonStyle(c, style: FontStyle.italic),
                        child: Text(ex),
                      ),
                  ],
                ),
                if (_toAksara)
                  CheckboxListTile(
                    value: _murda,
                    onChanged: (v) => setState(() => _murda = v ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    activeColor: c.ink,
                    checkColor: c.paper,
                    title: Text('Aksara murda untuk huruf kapital', style: _text(size: 15, color: c.ink)),
                    subtitle: Text('Huruf kapital di awal kata', style: _text(size: 13, color: c.muted)),
                  ),
                const SizedBox(height: 32),
                Container(
                  constraints: const BoxConstraints(minHeight: 200),
                  padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
                  decoration: BoxDecoration(
                    color: c.band,
                    border: Border(top: BorderSide(color: c.gold, width: 2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _toAksara ? 'Hasil Aksara Jawa' : 'Hasil Latin',
                              style: _text(size: 14, color: c.muted),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: output.isEmpty ? null : _copy,
                            icon: const Icon(Icons.content_copy_rounded, size: 18),
                            label: const Text('Salin'),
                            style: _buttonStyle(c, weight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AnimatedSwitcher(
                        duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
                        child: output.isEmpty
                            ? Padding(
                                key: const ValueKey('empty'),
                                padding: const EdgeInsets.symmetric(vertical: 24),
                                child: Text(
                                  'Hasil akan muncul di sini. Ketik teks di atas untuk mulai.',
                                  style: _text(size: 18, color: c.muted, style: FontStyle.italic),
                                ),
                              )
                            : Padding(
                                key: ValueKey(output),
                                padding: const EdgeInsets.only(top: 8),
                                child: SelectableText(
                                  output,
                                  style: _toAksara
                                      ? _text(size: 40, color: c.ink, height: 1.7)
                                      : _text(size: 22, color: c.ink),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                TextButton.icon(
                  onPressed: () => setState(() => _keyboard = !_keyboard),
                  icon: Icon(_keyboard ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down),
                  label: Text(_keyboard ? 'Tutup keyboard aksara' : 'Buka keyboard aksara'),
                  style: _buttonStyle(c),
                ),
                AnimatedSize(
                  duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  alignment: Alignment.topCenter,
                  child: _keyboard
                      ? Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: _backspace,
                                  icon: const Icon(Icons.backspace_outlined, size: 18),
                                  label: const Text('Hapus karakter'),
                                  style: _buttonStyle(c),
                                ),
                              ),
                              _KeyGrid(keys: _baseKeys, onTap: _insert),
                              _KeyGrid(keys: _signKeys, onTap: _insert, withBase: true),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Latin / Aksara direction as two underlined tabs sitting on a ruled line.
class _ModeTabs extends StatelessWidget {
  const _ModeTabs({required this.toAksara, required this.onChanged});

  final bool toAksara;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = _Ink.of(context);
    return Container(
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.rule))),
      child: Wrap(
        spacing: 24,
        children: [
          _ModeTab(label: 'Latin → Aksara', selected: toAksara, ink: c.ink, gold: c.gold, muted: c.muted, onTap: () => onChanged(true)),
          _ModeTab(label: 'Aksara → Latin', selected: !toAksara, ink: c.ink, gold: c.gold, muted: c.muted, onTap: () => onChanged(false)),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.selected,
    required this.ink,
    required this.gold,
    required this.muted,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color ink;
  final Color gold;
  final Color muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      // Keep the semantics tap action even though the InkWell's own semantics
      // are excluded, so assistive tech activation still switches mode.
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        hoverColor: gold.withValues(alpha: 0.10),
        splashColor: gold.withValues(alpha: 0.16),
        highlightColor: gold.withValues(alpha: 0.10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 10, 0, 8),
              child: Text(
                label,
                style: _text(
                  size: 16,
                  color: selected ? ink : muted,
                  weight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            AnimatedContainer(
              duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
              height: 2,
              width: 40,
              color: selected ? gold : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }
}

class _KeyGrid extends StatelessWidget {
  const _KeyGrid({required this.keys, required this.onTap, this.withBase = false});

  final List<(String, String)> keys;
  final ValueChanged<String> onTap;
  final bool withBase;

  @override
  Widget build(BuildContext context) {
    final c = _Ink.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        // One pixel is reserved for the grid's left border.
        final inner = constraints.maxWidth - 1;
        final perRow = (inner / 72).floor().clamp(5, 10);
        final cellWidth = inner / perRow;
        return Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: c.rule), left: BorderSide(color: c.rule)),
          ),
          child: Wrap(
            children: [
              for (final (char, label) in keys)
                Semantics(
                  button: true,
                  label: label,
                  // Expose the tap action for screen readers and semantic clicks.
                  onTap: () => onTap(char),
                  excludeSemantics: true,
                  child: InkWell(
                    onTap: () => onTap(char),
                    hoverColor: c.gold.withValues(alpha: 0.10),
                    splashColor: c.gold.withValues(alpha: 0.16),
                    highlightColor: c.gold.withValues(alpha: 0.10),
                    child: Container(
                      width: cellWidth,
                      height: 68,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          right: BorderSide(color: c.rule),
                          bottom: BorderSide(color: c.rule),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            withBase ? 'ꦲ$char' : char,
                            style: _text(size: 24, color: c.ink, height: 1.3),
                          ),
                          Text(label, style: _text(size: 11, color: c.muted)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

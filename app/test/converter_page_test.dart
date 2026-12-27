import 'package:aksara_jawa/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void _useLargeView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1280, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

List<MethodCall> _mockPlatform({bool failClipboard = false}) {
  final calls = <MethodCall>[];
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    calls.add(call);
    if (call.method == 'Clipboard.setData' && failClipboard) {
      throw PlatformException(code: 'clipboard-unavailable');
    }
    return null;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));
  return calls;
}

String _inputText(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

String _outputText(WidgetTester tester) =>
    tester.widget<SelectableText>(find.byType(SelectableText)).data!;

void main() {
  testWidgets('contoh mengisi input dan menampilkan hasil', (tester) async {
    _useLargeView(tester);
    _mockPlatform();
    await tester.pumpWidget(const AksaraJawaApp());

    expect(find.text('Teks Latin'), findsOneWidget);
    expect(find.text('e = pepet · é = taling'), findsOneWidget);
    expect(find.text('0 karakter'), findsOneWidget);
    expect(find.text('Hasil akan muncul di sini. Ketik teks di atas untuk mulai.'), findsOneWidget);
    expect(find.byType(SelectableText), findsNothing);

    await tester.tap(find.text('sugeng enjang'));
    await tester.pumpAndSettle();

    expect(_inputText(tester), 'sugeng enjang');
    expect(find.text('13 karakter'), findsOneWidget);
    expect(_outputText(tester), 'ꦱꦸꦒꦼꦁ ꦌꦤ꧀ꦗꦁ');
    final salin = tester.widget<TextButton>(find.widgetWithText(TextButton, 'Salin'));
    expect(salin.onPressed, isNotNull);
  });

  testWidgets('target tombol minimal 44px di semua platform', (tester) async {
    _useLargeView(tester);
    _mockPlatform();
    await tester.pumpWidget(const AksaraJawaApp());

    for (final label in ['hanacaraka', 'Buka keyboard aksara']) {
      final size = tester.getSize(find.widgetWithText(TextButton, label));
      expect(size.height, greaterThanOrEqualTo(44), reason: label);
    }
    await tester.tap(find.text('Buka keyboard aksara'));
    await tester.pumpAndSettle();
    for (final label in ['Hapus karakter', 'Tutup keyboard aksara']) {
      final size = tester.getSize(find.widgetWithText(TextButton, label));
      expect(size.height, greaterThanOrEqualTo(44), reason: label);
    }
    final key = tester.getSize(find.bySemanticsLabel('ha'));
    expect(key.height, greaterThanOrEqualTo(44));
  });

  testWidgets('centang murda mengubah huruf kapital awal kata', (tester) async {
    _useLargeView(tester);
    _mockPlatform();
    await tester.pumpWidget(const AksaraJawaApp());

    await tester.enterText(find.byType(TextField), 'Sugeng enjang');
    await tester.pumpAndSettle();
    expect(_outputText(tester), 'ꦱꦸꦒꦼꦁ ꦌꦤ꧀ꦗꦁ');

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(_outputText(tester), 'ꦯꦸꦒꦼꦁ ꦌꦤ꧀ꦗꦁ');

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(_outputText(tester), 'ꦱꦸꦒꦼꦁ ꦌꦤ꧀ꦗꦁ');
  });

  testWidgets('berpindah mode membersihkan input dan mengonversi arah sebaliknya', (tester) async {
    _useLargeView(tester);
    _mockPlatform();
    await tester.pumpWidget(const AksaraJawaApp());

    await tester.enterText(find.byType(TextField), 'hanacaraka');
    await tester.pumpAndSettle();
    expect(_outputText(tester), 'ꦲꦤꦕꦫꦏ');

    await tester.tap(find.text('Aksara → Latin'));
    await tester.pumpAndSettle();

    expect(_inputText(tester), isEmpty);
    expect(find.text('Ketik atau tempel Aksara Jawa di sini...'), findsOneWidget);
    expect(find.text('e = pepet · é = taling'), findsNothing);
    expect(find.byType(Checkbox), findsNothing);
    expect(find.text('Hasil akan muncul di sini. Ketik teks di atas untuk mulai.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'ꦲꦤꦕꦫꦏ');
    await tester.pumpAndSettle();
    expect(_outputText(tester), 'hanacaraka');
    expect(find.text('5 karakter'), findsOneWidget);
    expect(find.text('Hasil Latin'), findsOneWidget);
  });

  testWidgets('keyboard aksara menyisipkan karakter dan menghapusnya', (tester) async {
    _useLargeView(tester);
    _mockPlatform();
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const AksaraJawaApp());

    await tester.tap(find.text('Buka keyboard aksara'));
    await tester.pumpAndSettle();
    expect(find.text('Tutup keyboard aksara'), findsOneWidget);
    expect(find.text('Hapus karakter'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('ha'));
    await tester.pump();
    expect(_inputText(tester), 'ꦲ');

    await tester.tap(find.bySemanticsLabel('wulu'));
    await tester.pumpAndSettle();
    expect(_inputText(tester), 'ꦲꦶ');
    expect(_outputText(tester), 'ꦲꦶ');
    expect(find.text('2 karakter'), findsOneWidget);

    await tester.tap(find.text('Hapus karakter'));
    await tester.pumpAndSettle();
    expect(_inputText(tester), 'ꦲ');
    expect(_outputText(tester), 'ꦲ');

    await tester.tap(find.text('Hapus teks'));
    await tester.pumpAndSettle();
    expect(_inputText(tester), isEmpty);
    expect(find.text('Hasil akan muncul di sini. Ketik teks di atas untuk mulai.'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('node semantik tab dan tombol aksara punya aksi tap tunggal', (tester) async {
    _useLargeView(tester);
    _mockPlatform();
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const AksaraJawaApp());

    final tab = tester.getSemantics(find.bySemanticsLabel('Aksara → Latin'));
    expect(tab.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    tester.semantics.tap(find.semantics.byLabel('Aksara → Latin'));
    await tester.pumpAndSettle();
    expect(find.text('Hasil Latin'), findsOneWidget);

    await tester.tap(find.text('Buka keyboard aksara'));
    await tester.pumpAndSettle();
    final ka = tester.getSemantics(find.bySemanticsLabel(RegExp(r'^ka$')));
    expect(ka.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    expect(find.bySemanticsLabel(RegExp('^ka ')), findsNothing);

    tester.semantics.tap(find.semantics.byLabel(RegExp(r'^ka$')));
    await tester.pumpAndSettle();
    expect(_inputText(tester), 'ꦏ');
    expect(_outputText(tester), 'ka');
    handle.dispose();
  });

  testWidgets('tombol Salin menyalin hasil dan menampilkan snackbar', (tester) async {
    _useLargeView(tester);
    final calls = _mockPlatform();
    await tester.pumpWidget(const AksaraJawaApp());

    await tester.tap(find.text('hanacaraka'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salin'));
    await tester.pump();
    await tester.pump();

    final copy = calls.lastWhere((c) => c.method == 'Clipboard.setData');
    expect((copy.arguments as Map)['text'], 'ꦲꦤꦕꦫꦏ');
    expect(find.text('Teks disalin'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Teks disalin'), findsNothing);
  });

  testWidgets('kegagalan clipboard ditangani dengan pesan galat', (tester) async {
    _useLargeView(tester);
    final calls = _mockPlatform(failClipboard: true);
    await tester.pumpWidget(const AksaraJawaApp());

    await tester.tap(find.text('aku tresno'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salin'));
    await tester.pump();
    await tester.pump();

    expect(calls.where((c) => c.method == 'Clipboard.setData'), hasLength(1));
    expect(find.text('Gagal menyalin. Salin manual dari kotak hasil.'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('hitungan karakter aman untuk emoji', (tester) async {
    _useLargeView(tester);
    _mockPlatform();
    await tester.pumpWidget(const AksaraJawaApp());

    await tester.enterText(find.byType(TextField), '😀');
    await tester.pumpAndSettle();
    expect(find.text('1 karakter'), findsOneWidget);
  });

  testWidgets('tata letak 320px tidak meluap', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    _mockPlatform();
    await tester.pumpWidget(const AksaraJawaApp());

    final example = find.text('hanacaraka');
    await tester.ensureVisible(example);
    await tester.pumpAndSettle();
    await tester.tap(example);
    await tester.pumpAndSettle();
    expect(_outputText(tester), 'ꦲꦤꦕꦫꦏ');
    expect(tester.takeException(), isNull);

    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

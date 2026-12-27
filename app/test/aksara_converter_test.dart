import 'package:flutter_test/flutter_test.dart';
import 'package:aksara_jawa/aksara_converter.dart';

void main() {
  const cases = <String, String>{
    'hanacaraka': 'ꦲꦤꦕꦫꦏ',
    'sugeng enjang': 'ꦱꦸꦒꦼꦁ ꦌꦤ꧀ꦗꦁ',
    'aku tresno': 'ꦄꦏꦸ ꦠꦿꦼꦱ꧀ꦤꦺꦴ',
    'kanca': 'ꦏꦤ꧀ꦕ',
    'bangsa': 'ꦧꦁꦱ',
    'kursi': 'ꦏꦸꦂꦱꦶ',
    'ibu': 'ꦆꦧꦸ',
    'nggawa': 'ꦔ꧀ꦒꦮ',
    'mangan': 'ꦩꦔꦤ꧀',
  };

  for (final e in cases.entries) {
    test('"${e.key}" round trips', () {
      expect(latinToAksara(e.key), e.value);
      expect(aksaraToLatin(e.value), e.key);
    });
  }

  test('murda only for capitalised first letter', () {
    expect(latinToAksara('Sugeng', useMurda: true), 'ꦯꦸꦒꦼꦁ');
    expect(latinToAksara('sugeng', useMurda: true), 'ꦱꦸꦒꦼꦁ');
  });

  test('sigeg keeps inherent a in reverse', () {
    expect(aksaraToLatin('ꦩꦁ'), 'mang');
  });

  test('cakra and pengkal clusters round trip', () {
    const clusters = <String, String>{
      'krya': 'ꦏꦿꦾ',
      'krsna': 'ꦏꦿ꧀ꦱ꧀ꦤ',
      'kr': 'ꦏꦿ꧀',
      'kry': 'ꦏꦿꦾ꧀',
      'sentral': 'ꦱꦼꦤ꧀ꦠꦿꦭ꧀',
      'satriya': 'ꦱꦠꦿꦶꦪ',
      'kresna': 'ꦏꦿꦼꦱ꧀ꦤ',
      'ngrasa': 'ꦔꦿꦱ',
      'tresna': 'ꦠꦿꦼꦱ꧀ꦤ',
    };
    for (final e in clusters.entries) {
      expect(latinToAksara(e.key), e.value, reason: e.key);
      expect(aksaraToLatin(e.value), e.key, reason: e.key);
    }
  });

  test('e is pepet and é is taling', () {
    expect(latinToAksara('sega'), 'ꦱꦼꦒ');
    expect(latinToAksara('séga'), 'ꦱꦺꦒ');
    expect(aksaraToLatin('ꦱꦼꦒ'), 'sega');
    expect(aksaraToLatin('ꦱꦺꦒ'), 'séga');
  });

  test('foreign letters are approximated', () {
    expect(
      latinToAksara('fajar video zebra quran xenon'),
      'ꦥꦗꦂ ꦮꦶꦢꦼꦲꦺꦴ ꦗꦼꦧꦿ ꦏꦸꦫꦤ꧀ ꦱꦼꦤꦺꦴꦤ꧀',
    );
  });

  test('vowels after vowels use ha carrier in reverse', () {
    expect(latinToAksara('sinau'), 'ꦱꦶꦤꦲꦸ');
    expect(aksaraToLatin('ꦱꦶꦤꦲꦸ'), 'sinahu');
    expect(latinToAksara('nyai'), 'ꦚꦲꦶ');
    expect(latinToAksara('pantai'), 'ꦥꦤ꧀ꦠꦲꦶ');
  });

  test('digits, punctuation and line breaks pass through', () {
    const latin = 'Sugeng enjang!\nSugeng rawuh, 2026.';
    const aksara = 'ꦱꦸꦒꦼꦁ ꦌꦤ꧀ꦗꦁ!\nꦱꦸꦒꦼꦁ ꦫꦮꦸꦃ, 2026.';
    expect(latinToAksara(latin), aksara);
    expect(aksaraToLatin(aksara), 'sugeng enjang!\nsugeng rawuh, 2026.');
  });

  test('murda falls back when a letter has no murda form', () {
    expect(latinToAksara('Basa', useMurda: true), 'ꦨꦱ');
    expect(latinToAksara('Hanacaraka', useMurda: true), 'ꦲꦤꦕꦫꦏ');
    expect(latinToAksara('Aksara Jawa', useMurda: true), 'ꦄꦏ꧀ꦱꦫ ꦗꦮ');
  });

  test('common Javanese words round trip', () {
    const words = <String, String>{
      'sugeng rawuh': 'ꦱꦸꦒꦼꦁ ꦫꦮꦸꦃ',
      'maturnuwun': 'ꦩꦠꦸꦂꦤꦸꦮꦸꦤ꧀',
      'pangapunten': 'ꦥꦔꦥꦸꦤ꧀ꦠꦼꦤ꧀',
      'kula': 'ꦏꦸꦭ',
      'jenengan': 'ꦗꦼꦤꦼꦔꦤ꧀',
      'tembung': 'ꦠꦼꦩ꧀ꦧꦸꦁ',
      'aksara': 'ꦄꦏ꧀ꦱꦫ',
      'jawi': 'ꦗꦮꦶ',
      'kraton': 'ꦏꦿꦠꦺꦴꦤ꧀',
      'prabu': 'ꦥꦿꦧꦸ',
      'rahayu': 'ꦫꦲꦪꦸ',
      'mripat': 'ꦩꦿꦶꦥꦠ꧀',
      'talingan': 'ꦠꦭꦶꦔꦤ꧀',
      'cangkem': 'ꦕꦁꦏꦼꦩ꧀',
      'penggal': 'ꦥꦼꦁꦒꦭ꧀',
      'tanggung': 'ꦠꦁꦒꦸꦁ',
      'mlaku-mlaku': 'ꦩ꧀ꦭꦏꦸ-ꦩ꧀ꦭꦏꦸ',
      'sugeng enjing': 'ꦱꦸꦒꦼꦁ ꦌꦤ꧀ꦗꦶꦁ',
      'sugeng sonten': 'ꦱꦸꦒꦼꦁ ꦱꦺꦴꦤ꧀ꦠꦼꦤ꧀',
      'sugeng dalu': 'ꦱꦸꦒꦼꦁ ꦢꦭꦸ',
    };
    for (final e in words.entries) {
      expect(latinToAksara(e.key), e.value, reason: e.key);
      expect(aksaraToLatin(e.value), e.key, reason: e.key);
    }
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:foreverone/core/utils/formatters.dart';

void main() {
  formatTests();
  String f(String n) => movementNote(n, sale: 'Sale', purchase: 'Purchase');

  test('system notes with an id show just the kind', () {
    expect(f('Sale 470538d3-e5bd-423f-8cfd-d121952bfa0f'), 'Sale');
    expect(f('Purchase b6c0710c-c6f5-4f74-89f3-46a86576ee1f'), 'Purchase');
  });

  test('a typed reason is kept as written', () {
    expect(f(' Damaged cans '), 'Damaged cans');
    expect(f('Sale to a friend'), 'Sale to a friend');
  });
}

void formatTests() {
  const n = ' ';
  test('phone numbers get their groups, never split', () {
    expect(formatPhone('20123456'), '20${n}123${n}456');
    expect(formatPhone('74 371 600'), '74${n}371${n}600');
    expect(formatPhone('+216 71 234 510'), '+216 71 234 510');
    expect(formatPhone(null), '');
  });
  test('a number keeps its unit', () {
    expect(keepUnit('Concentré de tomate 800 g'), 'Concentré de tomate 800${n}g');
  });
}

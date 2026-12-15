import 'package:flutter_test/flutter_test.dart';
import 'package:foreverone/core/utils/formatters.dart';

void main() {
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

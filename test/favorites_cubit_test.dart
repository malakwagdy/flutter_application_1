import 'package:flutter_application_1/state/favorites_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FavoritesCubit', () {
    test('toggle adds a name', () {
      final cubit = FavoritesCubit();
      cubit.toggle('Japan');
      expect(cubit.state, contains('Japan'));
      cubit.close();
    });

    test('toggling twice removes it', () {
      final cubit = FavoritesCubit();
      cubit.toggle('Japan');
      cubit.toggle('Japan');
      expect(cubit.state, isEmpty);
      cubit.close();
    });

    test('toggle emits a NEW set', () {
      final cubit = FavoritesCubit();
      final oldState = cubit.state;
      cubit.toggle('Italy');
      expect(identical(oldState, cubit.state), isFalse);
      cubit.close();
    });
  });
}

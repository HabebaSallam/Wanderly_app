import 'package:flutter_test/flutter_test.dart';
import 'package:lab2_mobileprogramming/state/favorites_cubit.dart';

void main() {
  group('FavoritesCubit', () {
    test('starts with an empty set', () async {
      final cubit = FavoritesCubit();

      expect(cubit.state, isEmpty);

      await cubit.close();
    });

    test('toggle adds the name', () async {
      final cubit = FavoritesCubit();

      cubit.toggle('Japan');

      expect(cubit.state, contains('Japan'));

      await cubit.close();
    });

    test('toggling the same name twice gives an empty set', () async {
      final cubit = FavoritesCubit();

      cubit.toggle('Japan');
      cubit.toggle('Japan');

      expect(cubit.state, isEmpty);

      await cubit.close();
    });

    test('toggle emits a new set', () async {
      final cubit = FavoritesCubit();
      final oldState = cubit.state;

      cubit.toggle('Italy');

      expect(identical(oldState, cubit.state), isFalse);

      await cubit.close();
    });
  });
}

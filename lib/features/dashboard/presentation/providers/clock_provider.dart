import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clock_provider.g.dart';

@riverpod
Stream<DateTime> clock(Ref ref) async* {
  while (true) {
    yield DateTime.now();
    await Future.delayed(const Duration(milliseconds: 100));
  }
}

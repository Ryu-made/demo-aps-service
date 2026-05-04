import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/auth_repository.dart';
import '../../../../core/network/token_storage.dart';

part 'auth_provider.g.dart';

@riverpod
class AuthNotifier extends _$AuthNotifier {
  final _repo = AuthRepository();

  @override
  bool build() => TokenStorage.get() != null;

  Future<void> login(String email, String password) async {
    final token = await _repo.login(email, password);
    TokenStorage.save(token);
    state = true;
  }

  void logout() {
    TokenStorage.clear();
    state = false;
  }
}

import 'package:kiraya_central/features/authentication/data/datasources/auth_remote_datasource.dart';
import 'package:kiraya_central/features/authentication/data/models/user_model.dart';
import 'package:kiraya_central/features/authentication/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({AuthRemoteDataSource? remoteDataSource})
      : _remote = remoteDataSource ?? AuthRemoteDataSourceImpl();

  final AuthRemoteDataSource _remote;

  @override
  Future<AuthResponseModel> loginWithEmail({
    required String email,
    required String password,
  }) =>
      _remote.loginWithEmail(email: email, password: password);

  @override
  Future<RegisterResponseModel> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) =>
      _remote.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
      );

  @override
  Future<AuthResponseModel> loginWithGoogle(String idToken) =>
      _remote.loginWithGoogle(idToken);

  @override
  Future<AuthResponseModel> refreshToken() => _remote.refreshToken();

  @override
  Future<void> forgotPassword({required String email}) =>
      _remote.forgotPassword(email: email);
}

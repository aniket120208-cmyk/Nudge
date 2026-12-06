class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthCancelledException extends AppException {
  const AuthCancelledException() : super('Sign-in was cancelled');
}

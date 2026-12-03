/// Exception to be thrown from a `load` function of a `FutureLoadingScreen`.
///
/// The [message] is shown to the user instead of a generic error message.
/// If [close] is true, the error screen offers to close the current screen instead of retrying.
class LoadingException implements Exception {
  final String message;
  final bool close;

  LoadingException({required this.message, this.close = false});

  @override
  String toString() => 'LoadingException: $message';
}

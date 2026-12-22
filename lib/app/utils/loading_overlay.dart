import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/theme/theme.dart';
import 'package:gruene_app/app/utils/error.dart';
import 'package:gruene_app/app/utils/show_snack_bar.dart';

class LoadingOverlay {
  OverlayEntry? _entry;
  int _refCount = 0;

  bool get isShown => _entry != null;

  void _show(BuildContext context) {
    if (_entry == null) {
      final entry = OverlayEntry(
        builder: (_) => Stack(
          children: [
            ModalBarrier(dismissible: false, color: ThemeColors.text.withValues(alpha: 0.5)),
            Center(child: CircularProgressIndicator()),
          ],
        ),
      );
      // Overlay.of does not work for the root navigator
      Navigator.of(context, rootNavigator: true).overlay!.insert(entry);
      _entry = entry;
    }
    _refCount++;
  }

  void _hide() {
    if (_refCount > 0) _refCount--;
    if (_refCount > 0) return;
    _entry?.remove();
    _entry = null;
  }
}

Future<T?> tryAndNotify<T>({
  required Future<T> Function() function,
  required BuildContext context,
  void Function(BuildContext rootContext, T value)? onSuccess,
  String Function(Object error) getErrorMessage = getErrorMessage,
  void Function(BuildContext rootContext, Object error)? onError,
  void Function(bool loading)? setLoading,
}) async {
  final overlay = GetIt.I<LoadingOverlay>();
  final rootContext = Navigator.of(context, rootNavigator: true).context;
  setLoading != null ? setLoading(true) : overlay._show(context);
  try {
    final value = await function();
    if (onSuccess != null && rootContext.mounted) {
      onSuccess(rootContext, value);
    }
    return value;
  } catch (error) {
    if (rootContext.mounted) {
      onError != null ? onError(rootContext, error) : showSnackBar(context: rootContext, text: getErrorMessage(error));
    }
  } finally {
    setLoading != null ? setLoading(false) : overlay._hide();
  }
  return null;
}

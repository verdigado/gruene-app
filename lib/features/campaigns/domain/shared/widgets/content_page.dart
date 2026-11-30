import 'package:flutter/material.dart';
import 'package:gruene_app/features/campaigns/domain/shared/widgets/custom_app_bar.dart';

class ContentPage extends StatelessWidget {
  final String title;
  final Widget child;
  final bool showBackButton;
  final Color? contentBackgroundColor;
  final Alignment alignment;
  final bool withScroll;

  const ContentPage({
    super.key,
    required this.title,
    required this.child,
    this.contentBackgroundColor,
    this.alignment = Alignment.center,
    this.showBackButton = true,
    this.withScroll = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // the Scaffold already ends its body at the keyboard, so the bottom padding would only add a gap above it; read
    // here, as the Scaffold hides the keyboard from its body
    final keyboardIsOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      backgroundColor: contentBackgroundColor ?? theme.colorScheme.secondary,
      body: Align(
        alignment: alignment,
        child: Padding(
          padding: EdgeInsets.only(bottom: keyboardIsOpen ? 0 : 50),
          child: withScroll
              ? SingleChildScrollView(
                  // a text field's selection handles would stay visible above the app bar when scrolled away
                  // (https://github.com/flutter/flutter/issues/13182), so scrolling ends the editing
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  child: child,
                )
              : child,
        ),
      ),
      appBar: CustomAppBar(title: title, showBackButton: showBackButton),
    );
  }
}

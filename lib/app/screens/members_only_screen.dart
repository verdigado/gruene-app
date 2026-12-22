import 'package:flutter/material.dart';
import 'package:gruene_app/app/constants/constants.dart';
import 'package:gruene_app/app/constants/urls.dart';
import 'package:gruene_app/app/theme/theme.dart';
import 'package:gruene_app/app/utils/open_url.dart';
import 'package:gruene_app/app/widgets/expanding_scroll_view.dart';
import 'package:gruene_app/i18n/translations.g.dart';

class MembersOnlyScreen extends StatelessWidget {
  const MembersOnlyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        const _NewsSkeleton(),
        ExpandingScrollView(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            const Spacer(),
            Center(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: ThemeColors.textLight, shape: BoxShape.circle),
                child: Icon(Icons.lock_outline, size: 32, color: theme.colorScheme.primary),
              ),
            ),
            const SizedBox(height: 8),
            Text(t.error.membersOnly.title, textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
            Text(t.error.membersOnly.description, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => openUrl(becomeMemberUrl, context),
              child: Text(
                t.error.membersOnly.becomeMember,
                style: theme.textTheme.titleMedium?.apply(color: theme.colorScheme.surface),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _NewsSkeleton extends StatelessWidget {
  const _NewsSkeleton();

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;
    return ExcludeSemantics(
      child: Container(
        padding: screenPadding.copyWith(bottom: 0),
        foregroundDecoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.2, 0.7],
            colors: [background.withValues(alpha: 0), background],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(
              spacing: 8,
              children: const [
                Expanded(child: _Bone(height: 40, radius: 12)),
                SizedBox(width: 40, child: _Bone(height: 40, radius: 10)),
                SizedBox(width: 40, child: _Bone(height: 40, radius: 10)),
              ],
            ),
            Expanded(
              child: ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                primary: false,
                padding: EdgeInsets.zero,
                itemBuilder: (_, _) => const _SkeletonCard(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.surface,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 128,
            decoration: BoxDecoration(
              color: ThemeColors.textLight,
              borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: const [
                _Bone(widthFactor: 0.8, height: 20),
                _Bone(height: 12),
                _Bone(widthFactor: 0.7, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bone extends StatelessWidget {
  final double widthFactor;
  final double height;
  final double radius;

  const _Bone({this.widthFactor = 1, required this.height, this.radius = 4});

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: height,
        decoration: BoxDecoration(color: ThemeColors.textLight, borderRadius: BorderRadius.circular(radius)),
      ),
    );
  }
}

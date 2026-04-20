// lib/pages/character_page.dart
import 'package:flutter/material.dart';
import '../data/watch_data.dart';
import '../watch/watch_background.dart';
import '../watch/watch_theme.dart';

class CharacterPage extends StatelessWidget {
  final WatchTitle title;
  final String characterName;
  final int? episodeNumber;
  final String? returnTo;

  const CharacterPage({
    super.key,
    required this.title,
    required this.characterName,
    this.episodeNumber,
    this.returnTo,
  });

  @override
  Widget build(BuildContext context) {
    final theme = themeByGenre[title.genre]!;
    final hallButtonStyle = hallButtonStyleByGenre[title.genre]!;
    final selectedEpisode = getSelectedEpisode(title.episodes, episodeNumber);
    final currentCharacterPath =
        '/watch/${title.slug}/character/${Uri.encodeComponent(characterName)}?episode=${selectedEpisode.number}';

    final backRoute =
        returnTo ?? '/watch/${title.slug}?episode=${selectedEpisode.number}';

    final relatedTitles = watchCatalog
        .where((item) => item.cast.contains(characterName))
        .toList();

    final characterImage =
        protagonistImageByName[characterName] ?? 'assets/images/main5.png';

    final roleText = characterName == (title.cast.isNotEmpty ? title.cast.first : '')
        ? protagonistRoleByGenre[title.genre]!
        : '${genreLabelMap[title.genre]} 주요 인물';

    final descText = characterName == (title.cast.isNotEmpty ? title.cast.first : '')
        ? protagonistDescByGenre[title.genre]!
        : '${characterName}이(가) 등장하는 작품들을 모아본 페이지';

    return Scaffold(
      body: Stack(
        children: [
          WatchBackground(genre: title.genre),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 920),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _HallPillButton(
                            label: '← 이전으로',
                            style: hallButtonStyle,
                            onTap: () {
                              if (Navigator.canPop(context)) {
                                Navigator.pop(context);
                              } else {
                                Navigator.pushNamed(context, backRoute);
                              }
                            },
                          ),
                          _ThemeChip(
                            text: genreLabelMap[title.genre]!,
                            theme: theme,
                          ),
                          _ThemeChip(
                            text: 'Character',
                            theme: theme,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _GlassPanel(
                        theme: theme,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(22),
                              child: Image.asset(
                                characterImage,
                                width: 124,
                                height: 150,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    characterName,
                                    style: TextStyle(
                                      color: theme.title,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    roleText,
                                    style: TextStyle(
                                      color: theme.accent,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    descText,
                                    style: TextStyle(
                                      color: theme.body,
                                      fontSize: 14,
                                      height: 1.7,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _GlassPanel(
                        theme: theme,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '작품',
                              style: TextStyle(
                                color: theme.accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '$characterName 등장 작품',
                              style: TextStyle(
                                color: theme.title,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (relatedTitles.isEmpty)
                              Text(
                                '이 인물이 연결된 작품이 아직 없어.',
                                style: TextStyle(
                                  color: theme.body,
                                  fontSize: 14,
                                  height: 1.7,
                                ),
                              )
                            else
                              Column(
                                children: relatedTitles.map((work) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 14),
                                    child: _CharacterWorkCard(
                                      title: work,
                                      theme: theme,
                                      onTap: () {
                                        Navigator.pushNamed(
                                          context,
                                          '/watch/${work.slug}?returnTo=${Uri.encodeComponent(currentCharacterPath)}',
                                        );
                                      },
                                    ),
                                  );
                                }).toList(),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CharacterWorkCard extends StatelessWidget {
  final WatchTitle title;
  final WatchThemeStyle theme;
  final VoidCallback onTap;

  const _CharacterWorkCard({
    required this.title,
    required this.theme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: theme.surface.withValues(alpha: 0.32),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: theme.shellBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(22),
              ),
              child: Image.asset(
                assetFromPublicPath(title.coverImage),
                width: 118,
                height: 148,
                fit: BoxFit.cover,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.title,
                      style: TextStyle(
                        color: theme.title,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title.subtitle,
                      style: TextStyle(
                        color: theme.accent,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      title.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: theme.body,
                        fontSize: 13,
                        height: 1.7,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _ThemeChip(
                          text: title.rating,
                          theme: theme,
                        ),
                        const SizedBox(width: 8),
                        _ThemeChip(
                          text: title.year,
                          theme: theme,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassPanel extends StatelessWidget {
  final WatchThemeStyle theme;
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _GlassPanel({
    required this.theme,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: theme.shell,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: theme.shellBorder),
      ),
      child: child,
    );
  }
}

class _ThemeChip extends StatelessWidget {
  final String text;
  final WatchThemeStyle theme;

  const _ThemeChip({
    required this.text,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.chipBackground,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: theme.chipBorder),
        boxShadow: theme.chipShadow,
      ),
      child: Text(
        text,
        style: TextStyle(
          color: theme.chipText,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

class _HallPillButton extends StatelessWidget {
  final String label;
  final HallButtonStyle style;
  final VoidCallback onTap;
  final bool compact;

  const _HallPillButton({
    required this.label,
    required this.style,
    required this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 16,
          vertical: compact ? 8 : 11,
        ),
        decoration: BoxDecoration(
          color: style.background,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: style.borderColor),
          boxShadow: style.boxShadow,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: style.color,
            fontSize: compact ? 11 : 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

String assetFromPublicPath(String path) {
  if (path.startsWith('/')) {
    return 'assets$path';
  }
  return path;
}
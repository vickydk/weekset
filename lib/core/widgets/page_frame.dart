import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'empty_state.dart';
import 'primary_button.dart';

/// Every page: a short label, a title, one quiet sentence, rows, and the
/// actions pinned at the bottom in the thumb zone.
class PageFrame extends StatelessWidget {
  const PageFrame({
    required this.title,
    this.eyebrow = '',
    this.lead = '',
    this.children = const [],
    this.actions = const [],
    this.error,
    this.tab = false,
    this.onRefresh,
    super.key,
  });

  final String eyebrow;
  final String title;
  final String lead;
  final List<Widget> children;
  final List<Widget> actions;

  /// Shown above the actions, where the thumb just was.
  final String? error;

  /// True inside a tab. The shell already has the scaffold.
  final bool tab;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final canPop = !tab && (Navigator.maybeOf(context)?.canPop() ?? false);
    Widget list = ListView(
      padding: EdgeInsets.fromLTRB(24, canPop ? 0 : 24, 24, 24),
      children: [
        if (canPop)
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: BackArrow(),
          ),
        if (eyebrow.isNotEmpty) ...[
          Eyebrow(eyebrow.toUpperCase()),
          const SizedBox(height: 8),
        ],
        Semantics(header: true, child: Text(title, style: text.headlineMedium)),
        if (lead.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(lead, style: text.bodyLarge?.copyWith(color: AppColors.muted)),
        ],
        const SizedBox(height: 16),
        ...children,
      ],
    );
    if (onRefresh != null) {
      list = RefreshIndicator(
        color: AppColors.charcoal,
        backgroundColor: AppColors.lime,
        onRefresh: onRefresh!,
        child: list,
      );
    }
    final body = Column(
      children: [
        Expanded(child: list),
        if (actions.isNotEmpty || error != null)
          _Actions(error: error, children: actions),
      ],
    );
    if (tab) return body;
    return Scaffold(body: SafeArea(child: body));
  }
}

/// Large text can make the actions taller than the phone, so they scroll too.
class _Actions extends StatelessWidget {
  const _Actions({required this.children, this.error});

  final List<Widget> children;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.5,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (error != null)
              Semantics(
                liveRegion: true,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    error!,
                    style: const TextStyle(color: AppColors.clay, fontSize: 14),
                  ),
                ),
              ),
            for (final (index, child) in children.indexed) ...[
              if (index > 0) const SizedBox(height: 8),
              child,
            ],
          ],
        ),
      ),
    );
  }
}

class BackArrow extends StatelessWidget {
  const BackArrow({super.key});

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(-12, 0),
      child: IconButton(
        tooltip: context.l10n.back,
        icon: const Icon(Icons.arrow_back, color: AppColors.muted),
        onPressed: () => Navigator.maybePop(context),
      ),
    );
  }
}

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.lime,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
    );
  }
}

/// A quiet heading between groups of rows.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// The card every row sits on.
class CardSurface extends StatelessWidget {
  const CardSurface({
    required this.child,
    this.onTap,
    this.selected = false,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppTheme.radius);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: MergeSemantics(
        child: Semantics(
          button: onTap != null,
          selected: selected ? true : null,
          child: Material(
            color: AppColors.card,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(
                color: selected ? AppColors.lime : AppColors.line,
              ),
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.all(16),
                alignment: AlignmentDirectional.centerStart,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const rowTitle = TextStyle(
  color: AppColors.paper,
  fontSize: 16,
  fontWeight: FontWeight.w600,
);
const rowQuiet = TextStyle(color: AppColors.muted, fontSize: 14, height: 1.4);

/// An hour, a load or a change on the left, and what it belongs to beside it.
/// With large text the two sit under each other.
class RecordRow extends StatelessWidget {
  const RecordRow({
    required this.lead,
    required this.title,
    this.sub = '',
    this.trailing,
    this.onTap,
    this.isHour = true,
    this.dim = false,
    this.selected = false,
    super.key,
  });

  final String lead;
  final String title;
  final String sub;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// An hour is the largest text on its row.
  final bool isHour;
  final bool dim;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final big = Text(
      lead,
      style: TextStyle(
        color: dim ? AppColors.muted : AppColors.paper,
        fontSize: isHour ? 28 : 20,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
    );
    final about = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: dim ? rowTitle.copyWith(color: AppColors.muted) : rowTitle,
        ),
        if (sub.isNotEmpty) Text(sub, style: rowQuiet),
      ],
    );
    // Large letters or a narrow phone leave no room for three columns.
    final stacked =
        MediaQuery.textScalerOf(context).scale(10) > 13 ||
        MediaQuery.sizeOf(context).width < 350;
    return CardSurface(
      onTap: onTap,
      selected: selected,
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                big,
                about,
                if (trailing != null) ...[const SizedBox(height: 8), trailing!],
              ],
            )
          : Row(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 84),
                  child: big,
                ),
                const SizedBox(width: 12),
                Expanded(child: about),
                if (trailing != null) ...[const SizedBox(width: 8), trailing!],
              ],
            ),
    );
  }
}

/// A small label over its value. Tapping it opens the page that changes it.
class ValueRow extends StatelessWidget {
  const ValueRow({
    required this.label,
    required this.value,
    this.onTap,
    super.key,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return CardSurface(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: rowQuiet.copyWith(fontSize: 13)),
          const SizedBox(height: 2),
          Text(value, style: rowTitle),
        ],
      ),
    );
  }
}

/// A title over a quiet line.
class LinkRow extends StatelessWidget {
  const LinkRow({
    required this.title,
    this.sub = '',
    this.icon,
    this.trailing,
    this.onTap,
    this.selected = false,
    super.key,
  });

  final String title;
  final String sub;
  final IconData? icon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return CardSurface(
      onTap: onTap,
      selected: selected,
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: AppColors.muted),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: rowTitle),
                if (sub.isNotEmpty) Text(sub, style: rowQuiet),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

/// A short word at the end of a row.
class RowNote extends StatelessWidget {
  const RowNote(this.text, {this.color = AppColors.muted, super.key});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w600),
    );
  }
}

/// The second action. A card, never lime.
class CardButton extends StatelessWidget {
  const CardButton({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: double.infinity,
        minHeight: AppTheme.actionHeight,
      ),
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.card,
          foregroundColor: AppColors.paper,
          side: const BorderSide(color: AppColors.line),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radius),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

/// A quiet way back or a smaller choice. Clay when it ends something.
class TextLink extends StatelessWidget {
  const TextLink({
    required this.label,
    required this.onPressed,
    this.ends = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool ends;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: ends ? AppColors.clay : AppColors.lime,
          minimumSize: const Size(48, AppTheme.actionHeight),
          padding: EdgeInsets.zero,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        child: Text(label),
      ),
    );
  }
}

/// Loads what a page needs, and says so when it does not arrive. A later
/// reload that fails keeps what is on the screen.
class Loader<T> extends StatefulWidget {
  const Loader({
    required this.load,
    required this.builder,
    this.tab = false,
    this.listen,
    super.key,
  });

  /// Loads again when this rings, for a page that stays under another one.
  final Listenable? listen;
  final Future<T> Function() load;
  final Widget Function(
    BuildContext context,
    T data,
    Future<void> Function() reload,
  )
  builder;
  final bool tab;

  @override
  State<Loader<T>> createState() => _LoaderState<T>();
}

class _LoaderState<T> extends State<Loader<T>> {
  T? _data;
  Object? _error;

  @override
  void initState() {
    super.initState();
    widget.listen?.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    widget.listen?.removeListener(_load);
    super.dispose();
  }

  int _asked = 0;

  Future<void> _load() async {
    final mine = ++_asked;
    try {
      final data = await widget.load();
      // An older answer never replaces a newer one.
      if (!mounted || mine != _asked) return;
      setState(() {
        _data = data;
        _error = null;
      });
    } on Object catch (error) {
      if (!mounted || mine != _asked) return;
      if (_data != null) say(context, errorText(context.l10n, error));
      setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (data != null) return widget.builder(context, data, _load);
    final l10n = context.l10n;
    final body = Padding(
      padding: const EdgeInsets.all(24),
      child: _error == null
          ? Semantics(
              liveRegion: true,
              child: Text(l10n.loading, style: rowQuiet),
            )
          : ListView(
              children: [
                if (!widget.tab)
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: BackArrow(),
                  ),
                EmptyState(
                  title: l10n.didNotLoad,
                  message: errorText(l10n, _error!),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: l10n.tryAgain,
                  onPressed: () {
                    setState(() => _error = null);
                    _load();
                  },
                ),
              ],
            ),
    );
    if (widget.tab) return body;
    return Scaffold(body: SafeArea(child: body));
  }
}

/// A short message at the bottom of the screen.
void say(BuildContext context, String message) {
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        // It lies over the actions, so it leaves soon.
        duration: const Duration(seconds: 2),
        content: Text(message),
      ),
    );
}

/// Opens a page over the tabs.
Future<T?> open<T>(BuildContext context, Widget page) =>
    Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => page));

/// One send at a time, with its error in words.
mixin Acting<W extends StatefulWidget> on State<W> {
  bool busy = false;
  String? error;

  /// True when [job] finished.
  Future<bool> act(Future<void> Function() job) async {
    if (busy) return false;
    setState(() {
      busy = true;
      error = null;
    });
    Object? failed;
    try {
      await job();
    } on Object catch (err) {
      failed = err;
    }
    if (!mounted) return failed == null;
    setState(() {
      busy = false;
      error = failed == null ? null : errorText(context.l10n, failed);
    });
    return failed == null;
  }

  void refuse(String message) => setState(() => error = message);
}

/// Loads something a page can live without. It is null until it arrives, and
/// stays null when it does not.
class Quiet<T> extends StatefulWidget {
  const Quiet({
    required this.load,
    required this.builder,
    this.listen,
    super.key,
  });

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T? data) builder;
  final Listenable? listen;

  @override
  State<Quiet<T>> createState() => _QuietState<T>();
}

class _QuietState<T> extends State<Quiet<T>> {
  T? _data;

  @override
  void initState() {
    super.initState();
    widget.listen?.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    widget.listen?.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final data = await widget.load();
      if (mounted) setState(() => _data = data);
    } on Object {
      // The page says what it says without it.
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _data);
}

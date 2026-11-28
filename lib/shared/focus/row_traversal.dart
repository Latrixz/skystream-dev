import 'package:flutter/widgets.dart';

/// Reading order, with UP and DOWN that step one row at a time.
///
/// Flutter's directional search looks for the next control in the focused
/// one's own column first, and only when that column is empty for the control
/// nearest across. A list whose rows end in different controls defeats it:
/// Nuvio's scraper rows all end in a play button and a switch, but only some
/// have a settings gear to their left, so DOWN from the repository's buttons
/// went straight to the first gear, and from there to the next gear, over
/// every scraper in between.
///
/// Here UP and DOWN go to the nearest row of this group above or below, and in
/// that row to the control nearest across. Where the group has no row that
/// way, and for LEFT and RIGHT, Flutter decides as before.
class RowTraversalPolicy extends ReadingOrderTraversalPolicy {
  RowTraversalPolicy({super.requestFocusCallback});

  @override
  bool inDirection(FocusNode currentNode, TraversalDirection direction) {
    final down = direction == TraversalDirection.down;
    if (!down && direction != TraversalDirection.up) {
      return super.inDirection(currentNode, direction);
    }
    final scope = currentNode.nearestScope;
    final focused = scope?.focusedChild;
    if (scope == null || focused == null) {
      return super.inDirection(currentNode, direction);
    }
    final from = focused.rect;
    final beyond = [
      for (final node in scope.traversalDescendants)
        if (node != focused &&
            FocusTraversalGroup.maybeOfNode(node) == this &&
            (down
                ? node.rect.center.dy > from.bottom
                : node.rect.center.dy < from.top))
          node,
    ];
    if (beyond.isEmpty) return super.inDirection(currentNode, direction);

    double rise(FocusNode node) => (node.rect.center.dy - from.center.dy).abs();
    final nearest = beyond.reduce((a, b) => rise(a) <= rise(b) ? a : b).rect;
    double across(FocusNode node) =>
        (node.rect.center.dx - from.center.dx).abs();
    final target = beyond
        .where(
          (node) =>
              node.rect.top < nearest.bottom && node.rect.bottom > nearest.top,
        )
        .reduce((a, b) => across(a) <= across(b) ? a : b);

    // A vertical step leaves Flutter's record of horizontal ones behind, so a
    // later LEFT or RIGHT doesn't retrace a move made in another row.
    invalidateScopeData(scope);
    requestFocusCallback(
      target,
      alignmentPolicy: down
          ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
          : ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    );
    return true;
  }
}

/// A row of its own inside Home (the category chips): LEFT and RIGHT move along it as usual, UP and DOWN go to
/// the rows around it by [HomeRowTraversalPolicy]. With Flutter's default policy here, DOWN from a chip found
/// nothing in the chips' own group and fell through to scrolling the page, so focus stuck on the chips a while.
class HomeRowPartTraversalPolicy extends ReadingOrderTraversalPolicy {
  HomeRowPartTraversalPolicy({super.requestFocusCallback});

  @override
  bool inDirection(FocusNode currentNode, TraversalDirection direction) {
    if (direction == TraversalDirection.up ||
        direction == TraversalDirection.down) {
      final home = currentNode.nearestScope?.traversalDescendants
          .map(FocusTraversalGroup.maybeOfNode)
          .whereType<HomeRowTraversalPolicy>()
          .firstOrNull;
      if (home != null && home.stepRow(currentNode, direction)) return true;
    }
    return super.inDirection(currentNode, direction);
  }
}

/// Marks a section's header controls (View All, the ‹ › arrows, Clear All) for [HomeRowTraversalPolicy]:
/// LEFT and RIGHT move among them as usual; UP and DOWN follow the rows around them.
class SectionHeaderTraversalPolicy extends ReadingOrderTraversalPolicy {
  SectionHeaderTraversalPolicy({super.requestFocusCallback});

  @override
  bool inDirection(FocusNode currentNode, TraversalDirection direction) {
    if (direction == TraversalDirection.up ||
        direction == TraversalDirection.down) {
      final home = currentNode.nearestScope?.traversalDescendants
          .map(FocusTraversalGroup.maybeOfNode)
          .whereType<HomeRowTraversalPolicy>()
          .firstOrNull;
      if (home != null && home.stepRow(currentNode, direction)) return true;
    }
    return super.inDirection(currentNode, direction);
  }
}

/// Home's rows: UP and DOWN go to the nearest row of cards or chips that way, past the section headers between
/// them, and in that row to the control nearest across. A header (View All, the ‹ › arrows) is reached with UP
/// from the first card of its row. Flutter's own search picked whatever sat nearest: from Continue Watching it
/// landed on the category chips' edge or the next section's View All.
class HomeRowTraversalPolicy extends ReadingOrderTraversalPolicy {
  HomeRowTraversalPolicy({super.requestFocusCallback});

  /// Where [node] sits: in a section header, elsewhere inside this group (nested groups included, like the
  /// category chips'), or outside it (the top bar).
  _Place _placeOf(FocusNode node) {
    final context = node.context;
    if (context == null) return _Place.outside;
    var place = _Place.outside;
    var header = false;
    context.visitAncestorElements((element) {
      final widget = element.widget;
      if (widget is FocusTraversalGroup) {
        if (widget.policy is SectionHeaderTraversalPolicy) header = true;
        if (identical(widget.policy, this)) {
          place = header ? _Place.header : _Place.member;
          return false;
        }
      }
      return true;
    });
    return place;
  }

  @override
  bool inDirection(FocusNode currentNode, TraversalDirection direction) {
    if (direction != TraversalDirection.up &&
        direction != TraversalDirection.down) {
      return super.inDirection(currentNode, direction);
    }
    return stepRow(currentNode, direction) ||
        super.inDirection(currentNode, direction);
  }

  /// One row up or down from the focused control; false when this group has no row that way.
  bool stepRow(FocusNode currentNode, TraversalDirection direction) {
    final down = direction == TraversalDirection.down;
    final scope = currentNode.nearestScope;
    final focused = scope?.focusedChild;
    if (scope == null || focused == null) return false;
    final from = focused.rect;
    final places = <FocusNode, _Place>{
      for (final node in scope.traversalDescendants)
        if (node != focused && node.rect.width > 0) node: _placeOf(node),
    }..removeWhere((_, place) => place == _Place.outside);
    // UP from a card under its section's header buttons (View All, ‹ ›: they sit at the right end, above the
    // last cards) stops at them; from anywhere else, UP and DOWN pass headers by.
    final rowsAbove = places.entries
        .where(
          (e) =>
              e.value == _Place.member &&
              e.key.rect.bottom <= from.top &&
              _scrolls(e.key),
        )
        .map((e) => e.key.rect.bottom);
    final rowAboveBottom = rowsAbove.isEmpty
        ? double.negativeInfinity
        : rowsAbove.reduce((a, b) => a > b ? a : b);
    final allowHeader =
        !down &&
        places.entries.any(
          (e) =>
              e.value == _Place.header &&
              e.key.rect.bottom <= from.top &&
              e.key.rect.top >= rowAboveBottom &&
              e.key.rect.left < from.right &&
              e.key.rect.right > from.left,
        );
    // The rows scroll; the top bar doesn't. From a row, UP goes to the row above even when it has scrolled off
    // the screen (the top bar sits nearer, but only the first row should reach it); from the top bar, only DOWN
    // into what shows.
    final fromRow = _scrolls(focused);
    var beyond = [
      for (final e in places.entries)
        if ((e.value == _Place.member || allowHeader) &&
            (down
                ? e.key.rect.center.dy > from.bottom
                : e.key.rect.center.dy < from.top))
          e.key,
    ];
    if (fromRow && !down) {
      final rows = beyond.where(_scrolls).toList();
      if (rows.isNotEmpty) beyond = rows;
    } else if (!fromRow) {
      beyond = down
          ? beyond.where((n) => n.rect.top >= from.bottom).toList()
          : [];
    }
    if (beyond.isEmpty) return false;

    double rise(FocusNode node) => (node.rect.center.dy - from.center.dy).abs();
    final nearest = beyond.reduce((a, b) => rise(a) <= rise(b) ? a : b).rect;
    double across(FocusNode node) =>
        (node.rect.center.dx - from.center.dx).abs();
    final row = beyond
        .where(
          (n) => n.rect.top < nearest.bottom && n.rect.bottom > nearest.top,
        )
        .toList();
    // Prefer a card the row already shows whole: one cut at the edge would scroll the row sideways.
    final screen = scope.rect;
    final whole = row
        .where(
          (n) =>
              n.rect.left >= screen.left - 1 &&
              n.rect.right <= screen.right + 1,
        )
        .toList();
    final target = (whole.isNotEmpty ? whole : row).reduce(
      (a, b) => across(a) <= across(b) ? a : b,
    );

    requestFocusCallback(
      target,
      // A short glide rather than a jump: pressed quickly, each step picks up from where the last one is.
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOutCubic,
      alignmentPolicy: down
          ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
          : ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    );
    return true;
  }
}

enum _Place { member, header, outside }

/// Whether [node] sits in a vertically scrolling list (Home's rows), not in fixed chrome like the top bar.
bool _scrolls(FocusNode node) {
  final context = node.context;
  return context != null &&
      Scrollable.maybeOf(context, axis: Axis.vertical) != null;
}

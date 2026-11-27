import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';
import 'package:mobile/features/tasks/presentation/widgets/task_tile.dart';

/// Renders the task list with animated insertions, removals (collapse + slide),
/// and smooth vertical position gliding on sort or completion reorder.
class AnimatedTaskList extends StatefulWidget {
  const AnimatedTaskList({
    required this.tasks,
    required this.scrollController,
    required this.isLoadingMore,
    required this.onStatusToggle,
    required this.onTap,
    required this.onDelete,
    this.highlightedTaskId,
    this.animateInitialEntrance = false,
    super.key,
  });

  final List<TaskEntity> tasks;
  final ScrollController scrollController;
  final bool isLoadingMore;
  final ValueChanged<TaskEntity> onStatusToggle;
  final ValueChanged<TaskEntity> onTap;
  final ValueChanged<TaskEntity> onDelete;
  final String? highlightedTaskId;
  final bool animateInitialEntrance;

  @override
  State<AnimatedTaskList> createState() => _AnimatedTaskListState();
}

class _AnimatedTaskListState extends State<AnimatedTaskList> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  late List<TaskEntity> _items;
  final Map<String, int> _previousIndices = {};
  bool _hasAnimatedEntrance = false;

  @override
  void initState() {
    super.initState();
    _items = List<TaskEntity>.of(widget.tasks);
    for (var i = 0; i < _items.length; i++) {
      _previousIndices[_items[i].id] = i;
    }
    if (widget.animateInitialEntrance) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _hasAnimatedEntrance = true;
      });
    } else {
      _hasAnimatedEntrance = true;
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedTaskList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncItems(widget.tasks, oldLoadingMore: oldWidget.isLoadingMore);
  }

  void _syncItems(List<TaskEntity> next, {required bool oldLoadingMore}) {
    final nextById = <String, TaskEntity>{for (final t in next) t.id: t};
    final oldIndices = <String, int>{};
    for (var i = 0; i < _items.length; i++) {
      oldIndices[_items[i].id] = i;
    }

    final listState = _listKey.currentState;
    final reduced = AppMotion.isReduced(context);

    // If list state isn't ready or this is a massive replacement, snap cleanly.
    if (listState == null ||
        (_items.isEmpty && next.isNotEmpty) ||
        (_items.length - next.length).abs() > 15) {
      _items = List<TaskEntity>.of(next);
      _previousIndices
        ..clear()
        ..addEntries(
          List.generate(_items.length, (i) => MapEntry(_items[i].id, i)),
        );
      return;
    }

    // Remove loading footer before item reconciliation if it was present.
    if (oldLoadingMore && !widget.isLoadingMore) {
      listState.removeItem(
        _items.length,
        (context, animation) => const SizedBox.shrink(),
        duration: Duration.zero,
      );
    }

    // 1. Remove items no longer in `next` (reverse order keeps indices valid).
    for (var i = _items.length - 1; i >= 0; i--) {
      final existing = _items[i];
      if (!nextById.containsKey(existing.id)) {
        final removed = _items.removeAt(i);
        listState.removeItem(
          i,
          (context, animation) => _buildRemovedItem(removed, animation),
          duration: reduced ? Duration.zero : AppMotion.exit,
        );
      }
    }

    // 2. Reconcile order and insert new items.
    _previousIndices.clear();
    for (var targetIdx = 0; targetIdx < next.length; targetIdx++) {
      final target = next[targetIdx];
      final oldIdx = oldIndices[target.id];
      if (oldIdx != null) {
        _previousIndices[target.id] = oldIdx;
      }

      final currentIdx = _items.indexWhere((t) => t.id == target.id);
      if (currentIdx == -1) {
        _items.insert(targetIdx, target);
        listState.insertItem(
          targetIdx,
          duration: reduced ? Duration.zero : AppMotion.entrance,
        );
      } else {
        if (currentIdx != targetIdx) {
          final moved = _items.removeAt(currentIdx);
          _items.insert(targetIdx, moved);
        }
        _items[targetIdx] = target;
      }
    }

    // Add loading footer if newly loading more.
    if (!oldLoadingMore && widget.isLoadingMore) {
      listState.insertItem(_items.length, duration: Duration.zero);
    }
  }

  Widget _buildRemovedItem(TaskEntity task, Animation<double> animation) {
    final slideAnim = Tween<Offset>(
      begin: const Offset(-0.25, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animation, curve: AppMotion.exitCurve));
    final sizeAnim = CurvedAnimation(
      parent: animation,
      curve: AppMotion.exitCurve,
    );
    final fadeAnim = CurvedAnimation(
      parent: animation,
      curve: AppMotion.opacityCurve,
    );

    return SizeTransition(
      sizeFactor: sizeAnim,
      child: FadeTransition(
        opacity: fadeAnim,
        child: SlideTransition(
          position: slideAnim,
          child: IgnorePointer(
            child: TaskTile(
              task: task,
              onStatusToggle: () {},
              onTap: () {},
              onDelete: () {},
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTaskItem(
    BuildContext context,
    int index,
    Animation<double> animation,
  ) {
    if (index >= _items.length) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16.0),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }

    final task = _items[index];
    final prevIdx = _previousIndices[task.id];
    final indexDelta = prevIdx != null ? (prevIdx - index) : 0;
    final isHighlighted = widget.highlightedTaskId == task.id;
    final reduced = AppMotion.isReduced(context);

    Widget tile = TaskTile(
      key: ValueKey<String>(task.id),
      task: task,
      isHighlighted: isHighlighted,
      onStatusToggle: () => widget.onStatusToggle(task),
      onTap: () => widget.onTap(task),
      onDelete: () => widget.onDelete(task),
    );

    // Smooth vertical glide when reordered by sort or completion.
    if (!reduced && indexDelta != 0) {
      final startOffsetY = (indexDelta.clamp(-4, 4)) * 84.0;
      tile = TweenAnimationBuilder<double>(
        key: ValueKey<String>('reorder_${task.id}_$index'),
        tween: Tween<double>(begin: startOffsetY, end: 0.0),
        duration: AppMotion.medium,
        curve: AppMotion.entranceSlideCurve,
        builder: (context, dy, child) =>
            Transform.translate(offset: Offset(0, dy), child: child),
        child: tile,
      );
    }

    // Stagger entrance only for the first 6 cards on initial presentation.
    if (!reduced &&
        !_hasAnimatedEntrance &&
        widget.animateInitialEntrance &&
        index < AppMotion.maxStaggerItems) {
      tile = _StaggeredCardEntrance(
        delay: AppMotion.stagger * index,
        child: tile,
      );
    }

    // Insertion transition (e.g. newly created task or cleared filter).
    final scaleAnim = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: animation, curve: AppMotion.entranceScaleCurve),
    );
    final fadeAnim = CurvedAnimation(
      parent: animation,
      curve: AppMotion.opacityCurve,
    );

    return FadeTransition(
      opacity: fadeAnim,
      child: ScaleTransition(scale: scaleAnim, child: tile),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalCount = _items.length + (widget.isLoadingMore ? 1 : 0);

    return AnimatedList(
      key: _listKey,
      controller: widget.scrollController,
      padding: const EdgeInsets.only(top: 4, bottom: 88),
      initialItemCount: totalCount,
      itemBuilder: _buildTaskItem,
    );
  }
}

class _StaggeredCardEntrance extends StatefulWidget {
  const _StaggeredCardEntrance({required this.delay, required this.child});

  final Duration delay;
  final Widget child;

  @override
  State<_StaggeredCardEntrance> createState() => _StaggeredCardEntranceState();
}

class _StaggeredCardEntranceState extends State<_StaggeredCardEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.entrance,
    );
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final opacity = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.opacityCurve,
    );
    final slide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: AppMotion.entranceSlideCurve,
          ),
        );

    return FadeTransition(
      opacity: opacity,
      child: SlideTransition(position: slide, child: widget.child),
    );
  }
}

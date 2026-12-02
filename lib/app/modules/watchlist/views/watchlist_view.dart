import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_021/app/core/constants/app_colors.dart';
import 'package:trade_021/app/core/constants/app_strings.dart';
import 'package:trade_021/app/core/widgets/common.dart';
import 'package:trade_021/app/core/widgets/quote_row.dart';
import 'package:trade_021/app/data/models/stock.dart';
import 'package:trade_021/app/data/models/watchlist.dart';
import 'package:trade_021/app/modules/watchlist/controllers/watchlist_controller.dart';

class WatchlistView extends GetView<WatchlistController> {
  const WatchlistView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final all = controller.lists.toList(); // subscribe to list changes
      final list = controller.selected;

      return Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.watchlist),
          actions: [
            if (list != null)
              PopupMenuButton<String>(
                onSelected: (v) async {
                  if (v == 'rename') {
                    final name = await promptName(context,
                        title: 'Rename watchlist', initial: list.name);
                    if (name != null) controller.rename(list.id, name);
                  } else {
                    controller.delete(list.id);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'rename', child: Text('Rename')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
          ],
        ),
        body: Column(
          children: [
            _ListChips(
              all: all,
              selectedId: list?.id,
              onSelect: controller.select,
              onCreate: () => _create(context),
            ),
            Expanded(child: _body(context, list)),
          ],
        ),
        floatingActionButton: list == null
            ? null
            : FloatingActionButton.extended(
                onPressed: () => _openPicker(list.id),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add stocks'),
              ),
      );
    });
  }

  Widget _body(BuildContext context, Watchlist? list) {
    if (list == null) {
      return EmptyState(
        icon: Icons.bookmarks_outlined,
        title: 'No watchlists',
        message: 'Create a watchlist to track the stocks you care about.',
        actionLabel: 'New watchlist',
        onAction: () => _create(context),
      );
    }
    if (list.symbols.isEmpty) {
      return EmptyState(
        icon: Icons.show_chart_rounded,
        title: '${list.name} is empty',
        message: 'Add stocks to see their live prices here.',
        actionLabel: 'Add stocks',
        onAction: () => _openPicker(list.id),
      );
    }
    return ReorderableListView.builder(
      key: PageStorageKey(list.id),
      padding: const EdgeInsets.only(bottom: 96),
      buildDefaultDragHandles: false,
      itemCount: list.symbols.length,
      onReorder: (a, b) => controller.reorder(list.id, a, b),
      itemBuilder: (context, i) {
        final symbol = list.symbols[i];
        return Dismissible(
          key: ValueKey('${list.id}-$symbol'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            color: AppColors.loss.withAlpha(60),
            child: const Icon(Icons.delete_outline_rounded, color: AppColors.loss),
          ),
          onDismissed: (_) => controller.removeSymbol(list.id, symbol),
          child: Material(
            color: AppColors.bg,
            child: Row(
              children: [
                Expanded(
                  child: QuoteRow(symbol: symbol, onTap: () => controller.openTicket(symbol)),
                ),
                ReorderableDragStartListener(
                  index: i,
                  child: const Padding(
                    padding: EdgeInsets.fromLTRB(4, 12, 16, 12),
                    child: Icon(Icons.drag_handle_rounded, color: AppColors.muted),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _create(BuildContext context) async {
    final name = await promptName(context, title: 'New watchlist');
    if (name != null) controller.create(name);
  }

  void _openPicker(String listId) {
    Get.bottomSheet(
      Obx(() {
        final symbols = controller.lists.firstWhere((l) => l.id == listId).symbols;
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 20, 24, 8),
                child: Text('Add stocks',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ),
              for (final s in stocks)
                CheckboxListTile(
                  value: symbols.contains(s.symbol),
                  title: Text(s.symbol, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(s.name),
                  onChanged: (on) => on == true
                      ? controller.addSymbol(listId, s.symbol)
                      : controller.removeSymbol(listId, s.symbol),
                ),
            ],
          ),
        );
      }),
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
    );
  }
}

class _ListChips extends StatelessWidget {
  const _ListChips({
    required this.all,
    required this.selectedId,
    required this.onSelect,
    required this.onCreate,
  });
  final List<Watchlist> all;
  final String? selectedId;
  final ValueChanged<String> onSelect;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          for (final l in all)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(l.name),
                selected: selectedId == l.id,
                onSelected: (_) => onSelect(l.id),
              ),
            ),
          ActionChip(
            avatar: const Icon(Icons.add_rounded, size: 18),
            label: const Text('New'),
            onPressed: onCreate,
          ),
        ],
      ),
    );
  }
}

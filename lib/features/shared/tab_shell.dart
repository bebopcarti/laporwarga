import 'package:flutter/material.dart';

import '../../core/widgets/nav_bar.dart';

/// Tab mempertahankan state; animasi tab yang tersembunyi dimatikan.
class TabShell extends StatelessWidget {
  const TabShell({
    super.key,
    required this.items,
    required this.pages,
    required this.index,
    required this.onChanged,
    this.floating,
  });

  final List<NavItem> items;
  final List<Widget> pages;
  final int index;
  final ValueChanged<int> onChanged;
  final Widget? floating;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: IndexedStack(
            index: index,
            children: [
              for (var i = 0; i < pages.length; i++)
                TickerMode(enabled: i == index, child: pages[i]),
            ],
          ),
        ),
        floatingActionButton: floating,
        bottomNavigationBar:
            AppNavBar(items: items, index: index, onTap: onChanged),
      );
}

/// Lebar konten dibatasi agar tetap rapi di tablet/web.
class PageList extends StatelessWidget {
  const PageList({super.key, required this.children, this.onRefresh});

  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final list = LayoutBuilder(
      builder: (context, box) {
        final side = box.maxWidth > 640 ? (box.maxWidth - 600) / 2 : 20.0;
        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(side, 16, side, 96),
          itemCount: children.length,
          itemBuilder: (context, i) => children[i],
        );
      },
    );
    final refresh = onRefresh;
    return refresh == null
        ? list
        : RefreshIndicator(onRefresh: refresh, child: list);
  }
}

/// Status memuat/gagal/kosong yang dipakai bersama.
List<Widget> asyncContent({
  required bool loading,
  required String? error,
  required bool isEmpty,
  required VoidCallback onRetry,
  required Widget emptyView,
  required List<Widget> Function() builder,
  required Widget Function(String message, VoidCallback retry) errorView,
}) {
  if (loading && isEmpty) {
    return const [
      Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()))
    ];
  }
  if (error != null && isEmpty) return [errorView(error, onRetry)];
  if (isEmpty) return [emptyView];
  return builder();
}

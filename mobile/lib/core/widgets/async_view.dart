import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/widgets/state_views.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Menampilkan skeleton saat memuat, tampilan error dengan tombol coba lagi, keadaan kosong, atau data.
/// Builder harus mengembalikan widget yang dapat di-scroll agar tarik untuk memuat ulang berfungsi.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.provider,
    required this.builder,
    this.isEmpty,
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyTitle = 'Belum ada data',
    this.emptyMessage,
    this.emptyActionLabel,
    this.onEmptyAction,
    this.skeleton,
  });

  final AsyncProvider<T> provider;
  final Widget Function(BuildContext context, T data) builder;
  final bool Function(T data)? isEmpty;
  final IconData emptyIcon;
  final String emptyTitle;
  final String? emptyMessage;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;
  final Widget? skeleton;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AsyncProvider<T>>.value(
      value: provider,
      child: Consumer<AsyncProvider<T>>(
        builder: (context, p, _) {
          final data = p.data;
          if (data == null) {
            if (p.error != null) return ErrorState(message: p.error!, onRetry: p.load);
            return skeleton ?? const ListSkeleton();
          }
          final empty = isEmpty?.call(data) ?? false;
          return RefreshIndicator(
            color: AppColors.indigo,
            onRefresh: () => p.load(silent: true),
            child: empty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 48),
                      EmptyState(
                        icon: emptyIcon,
                        title: emptyTitle,
                        message: emptyMessage,
                        actionLabel: emptyActionLabel,
                        onAction: onEmptyAction,
                      ),
                    ],
                  )
                : builder(context, data),
          );
        },
      ),
    );
  }
}

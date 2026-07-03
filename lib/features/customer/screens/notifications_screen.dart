part of '../screens.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, this.showScaffold = false});

  final bool showScaffold;

  @override
  Widget build(BuildContext context) {
    final content = BlocBuilder<NotificationsCubit, NotificationsState>(
      builder: (context, state) {
        if (state.status == ViewStatus.loading && state.notifications.isEmpty) {
          return const AppLoader(label: 'Loading notifications...');
        }
        if (state.status == ViewStatus.failure) {
          return ErrorView(
            message: state.errorMessage ?? 'Failed to load notifications.',
            onRetry: () => context.read<NotificationsCubit>().load(),
          );
        }
        if (state.notifications.isEmpty) {
          return const EmptyView(
            title: 'No notifications',
            message: 'New updates will appear here.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: state.notifications.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final notification = state.notifications[index];
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                title: Text(notification.title),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(notification.message),
                ),
                trailing: notification.read
                    ? const Icon(Icons.done_all, color: Colors.green)
                    : TextButton(
                        onPressed: () => context
                            .read<NotificationsCubit>()
                            .markRead(notification.id),
                        child: const Text('Mark read'),
                      ),
                onTap: () => NotificationRouteHandler.openFromNotification(
                  context,
                  notification,
                ),
              ),
            );
          },
        );
      },
    );
    if (!showScaffold) {
      return content;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Alerts')),
      body: AppTheme.decoratedPage(child: content),
    );
  }
}

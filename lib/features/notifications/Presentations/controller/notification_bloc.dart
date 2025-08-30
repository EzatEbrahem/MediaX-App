import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/core/utils/enums.dart';
import 'package:social_app/features/notifications/Domain/usecases/get_notification_use_case.dart';
import 'package:social_app/features/notifications/Domain/usecases/load_initial_notifications_use_case.dart';
import 'package:social_app/features/notifications/Domain/usecases/marks_notification_as_read_use_case.dart';
import 'package:social_app/features/notifications/Domain/usecases/send_notification_use_case.dart';
import 'package:social_app/features/notifications/Domain/usecases/subscribe_to_notifications_use_case.dart';
import 'package:social_app/features/notifications/Domain/usecases/unsubscribe_notifications_use_case.dart';

import '../../../../core/usecase/base_usecase.dart';
import '../../Data/dataSource/notification_real_time_service.dart';
import '../../Domain/entities/notification_entity.dart';
import 'notification_events.dart';
import 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvents, NotificationState> {
  final SendNotificationUseCase sendNotification;
  final GetNotificationUseCase getNotifications;
  final MarksNotificationAsReadUseCase markAsRead;
  final LoadInitialNotificationsUseCase loadInitialNotificationsUseCase;
  final SubscribeToNotificationsUseCase subscribeToNotificationsUseCase;
  final UnsubscribeNotificationsUseCase unsubscribeNotificationsUseCase;

  NotificationBloc(
     this.loadInitialNotificationsUseCase,
     this.subscribeToNotificationsUseCase,
     this.unsubscribeNotificationsUseCase,
     this.sendNotification,
     this.getNotifications,
     this.markAsRead,
  ) : super(const NotificationState()) {
    on<SendNotificationEvent>((event, emit) async {
      emit(state.copyWith(notificationStatus: NotificationStatus.loading));
      final result = await sendNotification(event.notification,NoParameters());
      result.fold(
            (l) => emit(state.copyWith(error: l.message, notificationStatus: NotificationStatus.error)),
            (r) => emit(state.copyWith(error: '', notificationStatus: NotificationStatus.sent)),
      );
    });
    on<LoadNotificationsEvent>((event, emit) async {
      emit(state.copyWith(notificationStatus: NotificationStatus.loading));
      final result = await getNotifications(event.userId,NoParameters());
      result.fold(
            (l) => emit(state.copyWith(error: l.message, notificationStatus: NotificationStatus.error)),
            (r) => emit(state.copyWith(notifications: r,error: '', notificationStatus: NotificationStatus.get,
                unreadCount: r.where((n) => !n.isRead).length)),
      );
    });
    on<MarkAsReadEvent>((event, emit) async {
      final result = await markAsRead(event.notificationId, NoParameters());

      result.fold(
            (l) => emit(state.copyWith(error: l.message, notificationStatus: NotificationStatus.error)),
            (r) {
          final updatedList = state.notifications.map((n) {
            if (n.id == event.notificationId) {
              return n.copyWith(isRead: true);
            }
            return n;
          }).toList();

          final newUnreadCount = updatedList.where((n) => !n.isRead).length;

          emit(state.copyWith(
            notifications: updatedList,
            unreadCount: newUnreadCount,
            notificationStatus: NotificationStatus.read,
            error: '',
          ));
        },
      );
    });

    on<StartNotifications>((event, emit) async {
      emit(state.copyWith(notificationStatus: NotificationStatus.loading));
      await loadInitialNotificationsUseCase(event.userId, ({required notifications, required action}) {
        add(NotificationReceived(notifications, action));
      });

      await subscribeToNotificationsUseCase(event.userId, ({required notifications, required action}) {
        add(NotificationReceived(notifications, action));
      });
    });

    on<NotificationReceived>((event, emit) {
      emit(state.copyWith(notificationStatus: NotificationStatus.loading));
      final currentList = List<NotificationEntity>.from(state.notifications);
      final action = event.action;

      switch (action) {
        case NotificationRealtimeAction.initial:
          emit(state.copyWith(notificationStatus: NotificationStatus.loading));
          emit(state.copyWith(
            notifications: event.notifications,
            notificationStatus: NotificationStatus.loaded,
              unreadCount: currentList.where((n) => !n.isRead).length

      ));
          break;

        case NotificationRealtimeAction.inserted:
          final updated = [...event.notifications, ...currentList];
          emit(state.copyWith(
            notifications: updated,
            notificationStatus: NotificationStatus.received,
             unreadCount: updated.where((n) => !n.isRead).length
          ));
          break;

        case NotificationRealtimeAction.updated:
          final updatedList = currentList.map((n) {
            return event.notifications.any((e) => e.id == n.id)
                ? event.notifications.firstWhere((e) => e.id == n.id)
                : n;
          }).toList();

          emit(state.copyWith(
            notifications: updatedList,
            notificationStatus: NotificationStatus.updated,
              unreadCount: updatedList.where((n) => !n.isRead).length
          ));
          break;

        case NotificationRealtimeAction.deleted:
          final updatedList = currentList
              .where((n) => !event.notifications.any((e) => e.id == n.id))
              .toList();
          emit(state.copyWith(
            notifications: updatedList,
            notificationStatus: NotificationStatus.deleted,
              unreadCount: updatedList.where((n) => !n.isRead).length
          ));
          break;
      }
    });



    on<StopNotifications>((event, emit) async {
      await unsubscribeNotificationsUseCase(NoParameters(),NoParameters());
    });

  }

}

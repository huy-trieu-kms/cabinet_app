import 'dart:async';
import 'dart:convert';

import 'package:cabinet_app/core/logging/logging.dart';
import 'package:cabinet_app/features/notification/providers/local_notification_service.dart';
import 'package:flutter_client_sse/constants/sse_request_type_enum.dart';
import 'package:flutter_client_sse/flutter_client_sse.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../features/notification/providers/notification_provider.dart';
import '../../features/notification/data/notification_model.dart';
import '../../features/meetings/providers/metting_provider.dart';
import '../constants/api_path.dart';
import '../env/env.dart';

class SseService {
  final Ref ref;

  StreamSubscription<SSEModel>? _sub;

  // optional: re-broadcast to the rest of the app
  final _controller = StreamController<SSEModel>.broadcast();
  Stream<SSEModel> get eventStream => _controller.stream;

  String? _currentToken;
  late final ProviderSubscription<AuthState> _authSub;

  SseService(this.ref) {
    _authSub = ref.listen<AuthState>(authControllerProvider, (prev, next) {
      final t = next.token;
      if (t != null && t.isNotEmpty) {
        connect(t);
      } else {
        disconnect();
      }
    }, fireImmediately: true);

    final t = ref.read(authControllerProvider).token;
    if (t != null && t.isNotEmpty) connect(t);
  }

  bool get isConnected => _sub != null;

  void connect(String token) {
    // prevent duplicate connects on same token
    if (isConnected && _currentToken == token) {
      logger.info('SSE already connected with this token.');
      return;
    }
    // reconnect on token change
    if (isConnected && _currentToken != token) {
      disconnect();
    }
    _currentToken = token;

    final url = '${Env.apiBaseUrl}${ApiPath.sse}';

    logger.info('SSE connecting: $url');
    try {
      final stream =
          SSEClient.subscribeToSSE(
                method: SSERequestType.GET, // or POST if your backend needs it
                url: url,
                header: {
                  'Authorization': 'Bearer $token',
                  'Accept': 'text/event-stream',
                  'Cache-Control': 'no-cache',
                },
              )
              .handleError((error, stack) {
                logger.severe('SSE error: $error');
                final msg = error.toString();
                if (msg.contains('Unauthorized') || msg.contains('401')) {
                  ref.read(authControllerProvider.notifier).logout();
                }
              })
              .map((event) {
                logger.info(
                  'SSE id=${event.id} event=${event.event} data=${event.data}',
                );
                final data = event.data;

                if (data != null && data.contains('Unauthorized')) {
                  ref.read(authControllerProvider.notifier).logout();
                }

                if (data != null && data.isNotEmpty) {
                  try {
                    final json = jsonDecode(data);
                    if (json is Map) {
                      final type = json['type']?.toString();
                      final isNew = json['isNew'] == true;
                      final title =
                          (json['title']?.toString()) ??
                          (type == 'Meet' ? 'Cập nhật lịch họp' : 'Thông báo');
                      final body =
                          (json['body']?.toString()) ??
                          (json['content']?.toString() ??
                              'Bạn có cập nhật mới');
                      final count = json['count'];
                      final bodyWithCount = count != null
                          ? '$body (số: $count)'
                          : body;

                      // Notify when it makes sense (e.g., meeting events or any isNew)
                      if (type == 'Meet' || isNew) {
                        logger.info(
                          '[LOCAL NOTI] showing: $title | $bodyWithCount',
                        );
                        // Use notification id for deduplication
                        String? notiId;
                        if (json['id'] is String) {
                          notiId = json['id'] as String;
                        }
                        LocalNotificationService.showNotification(
                          title: title,
                          body: bodyWithCount,
                          payload: data,
                          notiId: notiId,
                        );
                        // Push to notification list provider and deduplicate
                        try {
                          final noti = NotificationModel.fromJson(
                            json.cast<String, dynamic>(),
                          );
                          ref
                              .read(notificationListProvider.notifier)
                              .pushNotification(noti);
                        } catch (_) {}
                      }
                    } else {
                      // Non-map JSON: still show raw
                      LocalNotificationService.showNotification(
                        title: 'Thông báo',
                        body: data,
                        payload: data,
                      );
                    }
                  } catch (e, st) {
                    // Non-JSON payloads: show raw, don’t fail silently
                    logger.severe('[LOCAL NOTI] json error: $e', st);
                    LocalNotificationService.showNotification(
                      title: 'Thông báo',
                      body: data,
                      payload: data,
                    );
                  }
                }
                return event;
              });

      _sub = stream.listen(
        (e) {
          logger.info(
            'SSE event received: id=${e.id}, event=${e.event}, data=${e.data}',
          );
          _controller.add(e);
          // If event is relevant to meetings, trigger refresh
          if (e.event == 'meeting_update' ||
              e.event == 'meeting_create' ||
              e.event == 'meeting_delete') {
            ref.read(meetingProvider.notifier).refresh();
          }
        },
        onError: (e) {
          logger.severe('SSE listen error: $e');
        },
        onDone: () {
          logger.info('SSE closed by server.');
          _sub = null;
        },
        cancelOnError: false,
      );
      logger.info('SSE subscription established: connection is active.');
    } catch (e) {
      logger.severe('SSE connection exception: $e');
      _sub?.cancel();
      _sub = null;
    }
  }

  void disconnect() {
    logger.info('SSE disconnecting...');
    _sub?.cancel();
    _sub = null;
  }

  void dispose() {
    logger.info('SSE disposing...');
    _authSub.close();
    disconnect();
    _controller.close();
  }
}

final sseServiceProvider = Provider<SseService>((ref) {
  final svc = SseService(ref);
  ref.onDispose(svc.dispose);
  return svc;
});

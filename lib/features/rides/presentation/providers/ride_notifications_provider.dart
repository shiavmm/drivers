import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/supabase_providers.dart';
import '../../../../core/models/ride_request.dart';

final rideNotificationsProvider = StreamProvider<RideRequest>((ref) {
  final isOnline = ref.watch(onlineStatusProvider);
  if (!isOnline) {
    return const Stream.empty();
  }

  final repository = ref.watch(rideRepositoryProvider);
  return repository.listenToNewRequests().where((request) {
    // Basic filtering: assigned to none or assigned specifically to this driver
    final currentUserId = ref.read(supabaseClientProvider).auth.currentUser?.id;
    return request.driverId == null || request.driverId == currentUserId;
  });
});

import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/models/ride_request.dart';

class RideRepository {
  final SupabaseClient _client;

  RideRepository(this._client);

  /// Fetches pending ride requests that are either unassigned or assigned to the current driver.
  Future<List<RideRequest>> getPendingRequests() async {
    final response = await _client
        .from('ride_requests')
        .select('*, profiles(full_name)')
        .eq('status', 'pending')
        .or('driver_id.is.null,driver_id.eq.${_client.auth.currentUser?.id}')
        .order('created_at', ascending: false);

    return (response as List).map((json) => RideRequest.fromJson(json)).toList();
  }

  /// Listens to real-time changes in the ride_requests table.
  Stream<List<RideRequest>> subscribeToRequests() {
    return _client
        .from('ride_requests')
        .stream(primaryKey: ['id'])
        .eq('status', 'pending')
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => RideRequest.fromJson(json)).toList());
  }

  /// Updates the status of a ride request with optimistic concurrency guard.
  Future<bool> updateRequestStatus(String requestId, String status) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return false;

    try {
      final response = await _client
          .from('ride_requests')
          .update({
            'status': status,
            'driver_id': userId,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', requestId)
          .eq('status', 'pending') // Concurrency guard: only update if still pending
          .select();

      return (response as List).isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Listens specifically for NEWly inserted ride requests.
  Stream<RideRequest> listenToNewRequests() {
    final controller = StreamController<RideRequest>.broadcast();
    
    _client.channel('ride_requests_notifications').onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'ride_requests',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'status',
        value: 'pending',
      ),
      callback: (payload) {
        if (payload.newRecord.isNotEmpty) {
          controller.add(RideRequest.fromJson(payload.newRecord));
        }
      },
    ).subscribe();

    return controller.stream;
  }
}

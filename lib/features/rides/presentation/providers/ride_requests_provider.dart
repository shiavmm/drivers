import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/supabase_providers.dart';
import '../../data/ride_repository.dart';
import '../../../../core/models/ride_request.dart';

final rideRequestsStreamProvider = StreamProvider<List<RideRequest>>((ref) {
  final isOnline = ref.watch(onlineStatusProvider);
  if (!isOnline) {
    return Stream.value([]);
  }
  
  final repository = ref.watch(rideRepositoryProvider);
  return repository.subscribeToRequests();
});

final rideRequestsControllerProvider = Provider((ref) {
  final repository = ref.watch(rideRepositoryProvider);
  return RideRequestsController(repository);
});

class RideRequestsController {
  final RideRepository _repository;

  RideRequestsController(this._repository);

  Future<bool> acceptRequest(String requestId) async {
    return _repository.updateRequestStatus(requestId, 'accepted');
  }

  Future<bool> rejectRequest(String requestId) async {
    return _repository.updateRequestStatus(requestId, 'rejected');
  }
}

import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/core/usecase/base_usecase.dart';
import 'package:social_app/features/Profile/Domain/repository/base_profile_repository.dart';

import '../entities/follow_request_entity.dart';

class GetPendingRequestsUseCase extends BaseUseCase<List<FollowRequestEntity>,String,NoParameters>{
  final BaseProfileRepository baseProfileRepository;
  GetPendingRequestsUseCase(this.baseProfileRepository);

  @override
  Future<Either<Failure, List<FollowRequestEntity>>> call(String userId , NoParameters ) {
    return baseProfileRepository.getPendingRequests(userId);
  }

}
import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/core/usecase/base_usecase.dart';
import 'package:social_app/features/Profile/Domain/repository/base_profile_repository.dart';

import '../../Data/dataSource/follow_real_time_service.dart';

class LoadInitialFollowRequestsUseCase extends BaseUseCase<void,String,FollowRequestsChangeCallback>{
  final BaseProfileRepository baseProfileRepository;
  LoadInitialFollowRequestsUseCase(this.baseProfileRepository);

  @override
  Future<Either<Failure,void>> call(String userId, FollowRequestsChangeCallback callback) {
    return baseProfileRepository.loadInitialFollowRequests(userId,callback);
  }

}
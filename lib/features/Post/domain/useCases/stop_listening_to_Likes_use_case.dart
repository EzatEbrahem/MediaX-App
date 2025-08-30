import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/repository/base_like_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class StopListeningToLikesUseCase extends BaseUseCase<void,String ,NoParameters> {
  final BaseLikeRepository baseLikeRepository;
  StopListeningToLikesUseCase(this.baseLikeRepository);
  @override
  Future<Either<Failure, void>> call(String postId,NoParameters) {
    return baseLikeRepository.stopListeningToLikes(postId);
  }
}
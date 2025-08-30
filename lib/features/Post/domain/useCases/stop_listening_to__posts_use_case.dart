import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/repository/base_post_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class StopListeningToPostsUseCase extends BaseUseCase<void,NoParameters,NoParameters> {
  final BasePostRepository basePostRepository;
  StopListeningToPostsUseCase(this.basePostRepository);
  @override
  Future<Either<Failure, void>> call(NoParameters p,NoParameters) {
    return basePostRepository.stopListeningToPosts();
  }
}
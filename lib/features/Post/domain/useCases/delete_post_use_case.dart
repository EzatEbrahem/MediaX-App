import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/repository/base_post_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class DeletePostUseCase extends BaseUseCase<void,String,NoParameters> {
  final BasePostRepository basePostRepository;
  DeletePostUseCase(this.basePostRepository);
  @override
  Future<Either<Failure, void>> call(String postId,NoParameters) {
    return basePostRepository.deletePost(postId);
  }
}
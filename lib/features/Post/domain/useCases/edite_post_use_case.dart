import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/repository/base_post_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class EditePostUseCase extends BaseUseCase<void,String,String> {
  final BasePostRepository basePostRepository;
  EditePostUseCase(this.basePostRepository);
  @override
  Future<Either<Failure, void>> call(String content,String postId ) {
    return basePostRepository.editePost(content, postId);
  }
}
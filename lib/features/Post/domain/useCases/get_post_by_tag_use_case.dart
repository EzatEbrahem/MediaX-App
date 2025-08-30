
import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/entities/post.dart';
import 'package:social_app/features/Post/domain/repository/base_post_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class GetPostByTagUseCase extends BaseUseCase<List<Post>,String,NoParameters> {
  final BasePostRepository basePostRepository;
  GetPostByTagUseCase(this.basePostRepository);
  @override
  Future<Either<Failure, List<Post>>> call(String tagId,NoParameters) {
    return basePostRepository.getPostsTagId(tagId);
  }
}
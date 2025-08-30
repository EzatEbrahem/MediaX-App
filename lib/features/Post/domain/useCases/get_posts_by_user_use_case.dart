import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/repository/base_post_repository.dart';
import '../../../../core/usecase/base_usecase.dart';
import '../entities/post.dart';

class GetPostsByUserUseCase extends BaseUseCase<List<Post>,String,NoParameters> {
  final BasePostRepository basePostRepository;
  GetPostsByUserUseCase(this.basePostRepository);
  @override
  Future<Either<Failure, List<Post>>> call(String userId,NoParameters) {
    return basePostRepository.getPostsByUser(userId);
  }
}
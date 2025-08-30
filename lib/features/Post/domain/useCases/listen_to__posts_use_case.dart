import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/entities/post.dart';
import 'package:social_app/features/Post/domain/repository/base_post_repository.dart';
import '../../../../core/usecase/base_usecase.dart';
import '../../data/dataSource/post_real_time_service.dart';

class ListenToPostsUseCase extends BaseUseCase<void,void Function(Post, PostRealtimeAction),NoParameters> {
  final BasePostRepository basePostRepository;
  ListenToPostsUseCase(this.basePostRepository);
  @override
  Future<Either<Failure, void>> call(void Function(Post, PostRealtimeAction) onChange,NoParameters) {
    return basePostRepository.startListeningToPosts(onChange);
  }
}
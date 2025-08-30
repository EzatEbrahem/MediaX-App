import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/data/dataSource/like_realtime_datasource.dart';
import 'package:social_app/features/Post/domain/repository/base_like_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class ListenToLikesUseCase extends BaseUseCase<void,String, LikeChangeCallback > {
  final BaseLikeRepository baseLikeRepository;
  ListenToLikesUseCase(this.baseLikeRepository);
  @override
  Future<Either<Failure, void>> call(String postId, LikeChangeCallback onChange) {
    return baseLikeRepository.startListeningToLikes(postId,onChange);
  }
}
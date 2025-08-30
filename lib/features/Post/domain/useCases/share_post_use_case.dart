import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/repository/base_share_repository.dart';
import '../../../../core/usecase/base_usecase.dart';

class SharePostUseCase extends BaseUseCase<void,String,String> {
  final BaseShareRepository baseShareRepository;
  SharePostUseCase(this.baseShareRepository);
  @override
  Future<Either<Failure, void>> call(String postId,String userId) {
    return baseShareRepository.sharePost(postId, userId);
  }
}
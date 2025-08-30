import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import 'package:social_app/features/Post/domain/repository/base_tag_repository.dart';
import '../../../../core/usecase/base_usecase.dart';
import '../entities/tag.dart';

class GetTagsByPostUseCase extends BaseUseCase<List<Tag>,String,NoParameters> {
  final BaseTagRepository baseTagRepository;
  GetTagsByPostUseCase(this.baseTagRepository);
  @override
  Future<Either<Failure, List<Tag>>> call(String postId,NoParameters) {
    return baseTagRepository.getTagsByPost(postId);
  }
}
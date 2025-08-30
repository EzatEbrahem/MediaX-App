import 'package:dartz/dartz.dart';
import 'package:social_app/core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';
import '../repository/base_tag_repository.dart';

class AddTagToPostUseCase extends BaseUseCase<void,String , List<String> > {
  final BaseTagRepository baseTagRepository;
  AddTagToPostUseCase(this.baseTagRepository);
  @override
  Future<Either<Failure, void>> call(String postId, List<String> tags) {
    return baseTagRepository.addTagToPost( postId,  tags);
  }
}
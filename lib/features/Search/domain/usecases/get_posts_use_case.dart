import 'package:dartz/dartz.dart';
import 'package:social_app/features/Search/domain/entities/post_search_entities.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';
import '../repository/base_search_repository.dart';

class GetPostsUseCase extends BaseUseCase<List<PostSearchEntities>,String,NoParameters>{
  final BaseSearchRepository baseSearchRepository;
  GetPostsUseCase(this.baseSearchRepository);
  @override
  Future<Either<Failure, List<PostSearchEntities>>> call(String content,NoParameters noParameter) async {
  
   return await baseSearchRepository.getPosts(content);

  }

}
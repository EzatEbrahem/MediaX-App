import 'package:dartz/dartz.dart';
import 'package:social_app/features/Search/domain/entities/tag_search_entities.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';
import '../repository/base_search_repository.dart';

class GetTagsUseCase extends BaseUseCase<List<TagSearchEntities>,String,NoParameters>{
  final BaseSearchRepository baseSearchRepository;
  GetTagsUseCase(this.baseSearchRepository);
  @override
  Future<Either<Failure, List<TagSearchEntities>>> call(String tag,NoParameters noParameter) async {
  
   return await baseSearchRepository.getTags(tag);

  }

}
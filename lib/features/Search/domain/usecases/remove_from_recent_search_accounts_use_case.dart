import 'package:dartz/dartz.dart';
import 'package:social_app/features/Search/domain/entities/accounts_entities.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';
import '../repository/base_search_repository.dart';

class RemoveFromRecentSearchAccountsUseCase extends BaseUseCase<void,AccountsEntities,NoParameters>{
  final BaseSearchRepository baseSearchRepository;
  RemoveFromRecentSearchAccountsUseCase(this.baseSearchRepository);
  @override
  Future<Either<Failure, void>> call(AccountsEntities account,NoParameters noParameter) async {
  
   return await baseSearchRepository.removeSearch(account);

  }

}
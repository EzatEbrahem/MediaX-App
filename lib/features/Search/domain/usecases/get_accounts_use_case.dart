import 'package:dartz/dartz.dart';
import 'package:social_app/features/Search/domain/entities/accounts_entities.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecase/base_usecase.dart';
import '../repository/base_search_repository.dart';

class GetAccountsUseCase extends BaseUseCase<List<AccountsEntities>,String,NoParameters>{
  final BaseSearchRepository baseSearchRepository;
  GetAccountsUseCase(this.baseSearchRepository);
  @override
  Future<Either<Failure, List<AccountsEntities>>> call(String accountName,NoParameters noParameter) async {
  
   return await baseSearchRepository.getAccounts(accountName);

  }

}
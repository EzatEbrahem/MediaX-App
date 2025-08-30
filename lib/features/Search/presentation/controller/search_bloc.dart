import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/core/usecase/base_usecase.dart';
import 'package:social_app/core/utils/enums.dart';
import 'package:social_app/features/Search/domain/usecases/clear_recent_search_accounts_use_case.dart';
import 'package:social_app/features/Search/domain/usecases/clear_recent_search_tags_use_case.dart';
import 'package:social_app/features/Search/domain/usecases/get_accounts_use_case.dart';
import 'package:social_app/features/Search/domain/usecases/get_posts_by_tag_id_use_case.dart';
import 'package:social_app/features/Search/domain/usecases/get_posts_use_case.dart';
import 'package:social_app/features/Search/domain/usecases/get_recent_search_accounts_use_case.dart';
import 'package:social_app/features/Search/domain/usecases/get_recent_search_tags_use_case.dart';
import 'package:social_app/features/Search/domain/usecases/get_tags_use_case.dart';
import 'package:social_app/features/Search/domain/usecases/remove_from_recent_search_accounts_use_case.dart';
import 'package:social_app/features/Search/domain/usecases/remove_from_recent_tag_search_use_case.dart';
import 'package:social_app/features/Search/domain/usecases/save_search_accounts_use_case.dart';
import 'package:social_app/features/Search/domain/usecases/save_search_tags_use_case.dart';
import 'package:social_app/features/Search/presentation/controller/search_events.dart';
import 'package:social_app/features/Search/presentation/controller/search_states.dart';

class SearchBloc extends Bloc<SearchEvents,SearchState>{
  final GetAccountsUseCase getAccountsUseCase;
  final GetPostsUseCase getPostsUseCase;
  final GetTagsUseCase getTagsUseCase;
  final SaveSearchAccountsUseCase saveSearchAccountsUseCase;
  final GetRecentSearchAccountsUseCase getRecentSearchAccountsUseCase;
  final ClearRecentSearchAccountsUseCase clearRecentSearchAccountsUseCase;
  final RemoveFromRecentSearchAccountsUseCase removeFromRecentSearchAccountsUseCase;
  final SaveSearchTagsUseCase saveSearchTagsUseCase;
  final GetRecentSearchTagsUseCase getRecentSearchTagsUseCase;
  final ClearRecentSearchTagsUseCase clearRecentSearchTagsUseCase;
  final RemoveFromRecentTagSearchUseCase removeFromRecentTagSearchUseCase;
  final GetPostsByTagIdUseCase getPostsByTagIdUseCase;
  SearchBloc(this.getAccountsUseCase, this.saveSearchAccountsUseCase, this.getRecentSearchAccountsUseCase, this.clearRecentSearchAccountsUseCase, this.removeFromRecentSearchAccountsUseCase, this.getPostsUseCase, this.getTagsUseCase, this.saveSearchTagsUseCase, this.getRecentSearchTagsUseCase, this.clearRecentSearchTagsUseCase, this.removeFromRecentTagSearchUseCase, this.getPostsByTagIdUseCase):super(SearchState()){
    on<GetAccountsEvent>((event,emit)async{
      emit(state.copyWith(accounts: [],searchErrorMessage: '',searchStates: SearchStates.loading,));
      final result=await getAccountsUseCase(event.accountName,NoParameters());
      result.fold(
              (l)=>emit(state.copyWith(accounts: [],searchErrorMessage: l.message,searchStates: SearchStates.error)),
              (r)=>emit(state.copyWith(accounts:r,searchErrorMessage: '',searchStates: SearchStates.getSearchAccount)),
      );
    });
    on<ClearSearchEvent>((event,emit)async{
      emit(state.copyWith(accounts: [],posts: [],tags: [],searchErrorMessage: '',searchStates: SearchStates.clearSearch));
    });
    on<AddToRecentTagsSearchEvent>((event,emit)async{
      emit(state.copyWith(recentTagsSearchErrorMessage: '',searchStates: SearchStates.loading));

      final result= await saveSearchTagsUseCase(event.tag,NoParameters());

      result.fold(
            (l)=>emit(state.copyWith(recentTagsSearchErrorMessage: l.message,searchStates: SearchStates.error)),
            (r){
          emit(state.copyWith(recentTagsSearchErrorMessage: '',searchStates: SearchStates.saveTag));
          add(LoadRecentTagsSearchesEvent());
        },
      );
    });
    on<AddToRecentSearchEvent>((event,emit)async{
      emit(state.copyWith(recentSearchErrorMessage: '',searchStates: SearchStates.loading));
     final result= await saveSearchAccountsUseCase(event.account,NoParameters());
      result.fold(
            (l)=>emit(state.copyWith(recentSearchErrorMessage: l.message,searchStates: SearchStates.error)),
            (r){
          emit(state.copyWith(recentSearchErrorMessage: '',searchStates: SearchStates.saveAccount));
          add(LoadRecentSearchesEvent());
        },
      );
    });
    on<LoadRecentSearchesEvent>((event,emit)async{
      emit(state.copyWith(recentSearchErrorMessage: '',searchStates: SearchStates.loading));
      final result= await getRecentSearchAccountsUseCase(NoParameters(),NoParameters());
      result.fold(
            (l)=>emit(state.copyWith(recentSearchErrorMessage: l.message,searchStates: SearchStates.error)),
            (r)=> emit(state.copyWith(recentAccountsSearches: r,recentSearchErrorMessage: '',searchStates: SearchStates.getRecentAccount)),
      );

    });
    on<RemoveFromRecentSearchEvent>((event,emit)async{
      emit(state.copyWith(recentSearchErrorMessage: '',searchStates: SearchStates.loading));
      final result= await removeFromRecentSearchAccountsUseCase(event.account,NoParameters());
      result.fold(
            (l)=>emit(state.copyWith(recentSearchErrorMessage: l.message,searchStates: SearchStates.error)),
            (r) {
              emit(state.copyWith(recentSearchErrorMessage: '',searchStates: SearchStates.removeAccount));
              add(LoadRecentSearchesEvent());
          },
      );
    });
    on<ClearRecentSearchesEvent>((event,emit)async{
      emit(state.copyWith(recentSearchErrorMessage: '',searchStates: SearchStates.loading));
      final result= await clearRecentSearchAccountsUseCase(NoParameters(),NoParameters());
      result.fold(
            (l)=>emit(state.copyWith(recentSearchErrorMessage: l.message,searchStates: SearchStates.error)),
            (r)=> emit(state.copyWith(recentAccountsSearches: [],recentSearchErrorMessage: '',searchStates: SearchStates.clearAccount)),

      );
    });
    on<ChangeTabEvent>((event, emit) {
      emit(state.copyWith(selectedTab: event.tab));
    });
    on<GetPostsSearch>((event,emit)async{
      emit(state.copyWith(recentSearchErrorMessage: '',searchStates: SearchStates.loading));
      final result= await getPostsUseCase(event.content,NoParameters());
      result.fold(
            (l)=>emit(state.copyWith(searchErrorMessage: l.message,searchStates: SearchStates.error)),
            (r)=> emit(state.copyWith(posts: r,searchErrorMessage: '',searchStates: SearchStates.post)),

      );
    });
    on<GetTagsSearch>((event,emit)async{
      emit(state.copyWith(recentSearchErrorMessage: '',searchStates: SearchStates.loading));
      final result= await getTagsUseCase(event.tag,NoParameters());
      result.fold(
            (l)=>emit(state.copyWith(searchErrorMessage: l.message,searchStates: SearchStates.error)),
            (r)=> emit(state.copyWith(tags: r,searchErrorMessage: '',searchStates: SearchStates.tag)),

      );
    });


    on<LoadRecentTagsSearchesEvent>((event,emit)async{
      emit(state.copyWith(recentTagsSearchErrorMessage: '',searchStates: SearchStates.loading));
      final result= await getRecentSearchTagsUseCase(NoParameters(),NoParameters());
      result.fold(
            (l)=>emit(state.copyWith(recentTagsSearchErrorMessage: l.message,searchStates: SearchStates.error)),
            (r)=> emit(state.copyWith(recentTagsSearches: r,recentTagsSearchErrorMessage: '',searchStates: SearchStates.getRecentTag)),
      );

    });
    on<RemoveFromRecentTagsSearchEvent>((event,emit)async{
      emit(state.copyWith(recentTagsSearchErrorMessage: '',searchStates: SearchStates.loading));
      final result= await removeFromRecentTagSearchUseCase(event.tag,NoParameters());
      result.fold(
            (l)=>emit(state.copyWith(recentTagsSearchErrorMessage: l.message,searchStates: SearchStates.error)),
            (r) {
          emit(state.copyWith(recentTagsSearchErrorMessage: '',searchStates: SearchStates.removeTag));
          add(LoadRecentTagsSearchesEvent());
        },
      );
    });
    on<ClearRecentTagsSearchesEvent>((event,emit)async{
      emit(state.copyWith(recentTagsSearchErrorMessage: '',searchStates: SearchStates.loading));
      final result= await clearRecentSearchTagsUseCase(NoParameters(),NoParameters());
      result.fold(
            (l)=>emit(state.copyWith(recentTagsSearchErrorMessage: l.message,searchStates: SearchStates.error)),
            (r)=> emit(state.copyWith(recentTagsSearches: [],recentTagsSearchErrorMessage: '',searchStates: SearchStates.clearTag)),

      );
    });
    on<GetPostsByTagIdEvent>((event, emit) async {
      emit(state.copyWith(searchStates: SearchStates.loading));
      final result = await getPostsByTagIdUseCase(event.tagId,NoParameters());

      result.fold(
            (l) => emit(state.copyWith(searchErrorMessage: l.message, searchStates: SearchStates.error)),
            (r) => emit(state.copyWith(posts: r, searchStates: SearchStates.viewPostsByTag)),
      );
    });

  }

}
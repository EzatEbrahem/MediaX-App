import 'package:equatable/equatable.dart';
import 'package:social_app/features/Search/domain/entities/accounts_entities.dart';
import 'package:social_app/features/Search/domain/entities/post_search_entities.dart';
import 'package:social_app/features/Search/domain/entities/tag_search_entities.dart';
import '../../../../core/utils/enums.dart';

class SearchState extends Equatable {
  final SearchStates searchStates;
  final List<AccountsEntities> accounts;
  final List<PostSearchEntities> posts;
  final List<TagSearchEntities> tags;
  final List<AccountsEntities> recentAccountsSearches;
  final List<TagSearchEntities> recentTagsSearches;
  final String searchErrorMessage;
  final String recentSearchErrorMessage;
  final String recentTagsSearchErrorMessage;
  final SearchTabType selectedTab;


  const SearchState({
    this.searchStates = SearchStates.initial,
    this.selectedTab = SearchTabType.accounts,
    this.accounts = const [],
    this.posts = const [],
    this.tags = const [],
    this.searchErrorMessage = '',
    this.recentAccountsSearches = const [],
    this.recentSearchErrorMessage = '',
    this.recentTagsSearches = const [],
    this.recentTagsSearchErrorMessage = '',

  });

  SearchState copyWith({
    SearchStates? searchStates,
    SearchTabType? selectedTab,
    List<AccountsEntities>? accounts,
    List<PostSearchEntities>? posts,
    List<TagSearchEntities>? tags,
    List<AccountsEntities>? recentAccountsSearches,
    List<TagSearchEntities>? recentTagsSearches,
    String? searchErrorMessage,
    String? recentSearchErrorMessage,
    String? recentTagsSearchErrorMessage,

  }) {
    return SearchState(
      searchStates: searchStates ?? this.searchStates,
      accounts: accounts ?? this.accounts,
      posts: posts ?? this.posts,
      tags: tags ?? this.tags,
      recentAccountsSearches: recentAccountsSearches ?? this.recentAccountsSearches,
      recentTagsSearches: recentTagsSearches ?? this.recentTagsSearches,
      searchErrorMessage: searchErrorMessage ?? this.searchErrorMessage,
      recentSearchErrorMessage: recentSearchErrorMessage ?? this.recentSearchErrorMessage,
      recentTagsSearchErrorMessage: recentTagsSearchErrorMessage ?? this.recentTagsSearchErrorMessage,
      selectedTab: selectedTab ?? this.selectedTab,
    );
  }

  @override
  List<Object?> get props => [recentTagsSearchErrorMessage,recentTagsSearches,tags,recentSearchErrorMessage,searchStates,accounts,searchErrorMessage,recentAccountsSearches,posts,selectedTab];
}

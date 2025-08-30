import 'package:equatable/equatable.dart';
import 'package:social_app/features/Search/domain/entities/accounts_entities.dart';
import 'package:social_app/features/Search/domain/entities/tag_search_entities.dart';
import '../../../../core/utils/enums.dart';

abstract class SearchEvents extends Equatable{}
class GetAccountsEvent extends SearchEvents{
  final String accountName;

  GetAccountsEvent(this.accountName);

  @override
  List<Object?> get props => [accountName];

}
class ClearSearchEvent extends SearchEvents{
  @override
  List<Object?> get props => [];
}
class LoadRecentSearchesEvent extends SearchEvents {
  @override
  List<Object?> get props => [];
}
class AddToRecentSearchEvent extends SearchEvents {
  final AccountsEntities account;
   AddToRecentSearchEvent(this.account);

  @override
  List<Object?> get props => [account];
}
class RemoveFromRecentSearchEvent extends SearchEvents {
  final AccountsEntities account;
   RemoveFromRecentSearchEvent(this.account);

  @override
  List<Object?> get props => [account];
}
class ClearRecentSearchesEvent extends SearchEvents {
  @override
  List<Object?> get props => [];
}
class GetPostsSearch extends SearchEvents {
  final String content;
  GetPostsSearch(this.content);
  @override
  List<Object?> get props => [content];
}
class GetTagsSearch extends SearchEvents {
  final String tag;
  GetTagsSearch(this.tag);
  @override
  List<Object?> get props => [tag];
}
class ChangeTabEvent extends SearchEvents {
  final SearchTabType tab;
  ChangeTabEvent(this.tab);
  @override
  List<Object?> get props => [tab];
}
class LoadRecentTagsSearchesEvent extends SearchEvents {
  @override
  List<Object?> get props => [];
}
class AddToRecentTagsSearchEvent extends SearchEvents {
  final TagSearchEntities tag;
  AddToRecentTagsSearchEvent(this.tag);

  @override
  List<Object?> get props => [tag];
}
class RemoveFromRecentTagsSearchEvent extends SearchEvents {
  final TagSearchEntities tag;
  RemoveFromRecentTagsSearchEvent(this.tag);

  @override
  List<Object?> get props => [tag];
}
class ClearRecentTagsSearchesEvent extends SearchEvents {
  @override
  List<Object?> get props => [];
}
class GetPostsByTagIdEvent extends SearchEvents {
  final String tagId;

  GetPostsByTagIdEvent(this.tagId);

  @override
  List<Object?> get props => [tagId];
}


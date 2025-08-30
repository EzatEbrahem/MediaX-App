import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:social_app/shared/widget/icon_broken.dart';
import 'package:social_app/core/utils/enums.dart';
import 'package:social_app/features/Post/presentation/controller/post_bloc.dart';
import 'package:social_app/features/Search/domain/entities/accounts_entities.dart';
import 'package:social_app/features/Search/domain/entities/tag_search_entities.dart';
import 'package:social_app/features/Search/presentation/components/search_discover_component.dart';
import 'package:social_app/features/Search/presentation/controller/search_bloc.dart';
import 'package:social_app/features/Search/presentation/controller/search_events.dart';
import 'package:social_app/features/Search/presentation/controller/search_states.dart';
import 'package:social_app/shared/widget/base_screen.dart';

import '../../../Authentication/Data/models/user_model.dart';
import '../../../Authentication/Domain/entities/user_entities.dart';
import '../../../Post/presentation/controller/post_states.dart';
import '../../../Post/presentation/screens/view_posts_by_tag_screen.dart';
import '../components/search_account_component.dart';
import '../components/search_tab_component.dart';
import '../components/search_tags_component.dart';

class SearchScreen extends StatelessWidget {
    const SearchScreen ({super.key});
  @override
  Widget build(BuildContext context) {
  final TextEditingController searchCtl=TextEditingController();
  final searchBloc = BlocProvider.of<SearchBloc>(context);
  final box = Hive.box<UserDataModel>('userBox');
   UserData user = box.get('user')!;

    return BaseScreen(
      onInit: () {
        searchBloc.add(LoadRecentTagsSearchesEvent());
        searchBloc.add(LoadRecentSearchesEvent());
      } ,
      onDispose: () {} ,
      builder: (context) =>  BlocListener<PostBloc,PostState>(
        listenWhen:(previous, current) =>previous.viewPostStates!=current.viewPostStates  ,
        listener: (context, state) {
              if(state.viewPostStates==ViewPostStates.viewed){
              Navigator.push(
              context,
              MaterialPageRoute(
              builder: (_) => ViewPostsByTagScreen( ),
              ),
              );
                    }
              },
        child: BlocBuilder<SearchBloc,SearchState>(
          buildWhen: (previous, current) => previous.searchStates!=current.searchStates||previous.selectedTab!=current.selectedTab,
          builder: (context, state)  {
            final bool isSearching = state.searchStates == SearchStates.getSearchAccount && searchCtl.text.isNotEmpty;
            final bool isRecent = state.searchStates == SearchStates.getRecentAccount|| state.searchStates == SearchStates.getRecentTag|| searchCtl.text.isEmpty;
            final List<AccountsEntities> usersToShow = isSearching ? state.accounts :isRecent? state.recentAccountsSearches:[];


            final bool isTagSearching = state.searchStates == SearchStates.tag && searchCtl.text.isNotEmpty;
            final bool isTagRecent = state.searchStates == SearchStates.getRecentTag || searchCtl.text.isEmpty;
            final List<TagSearchEntities> tagsToShow = isTagSearching ? state.tags :isTagRecent? state.recentTagsSearches:[];

            return LayoutBuilder(
              builder: (context, constraints) {
                final width=constraints.maxWidth;
                final height=constraints.maxHeight;
                return Scaffold(
                  backgroundColor: Colors.white,
                  body: SafeArea(
                    child: Padding(
                      padding:  EdgeInsets.only(top: height*0.02,right: width*0.02,left: width*0.02),
                      child: Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(width*0.08),
                            ),
                            child: TextField(
                              controller: searchCtl,
                              onSubmitted: (value){
                                if(value.isNotEmpty) {
                                  if(state.selectedTab == SearchTabType.accounts){
                                  searchBloc.add(
                                      GetAccountsEvent(value));
                                  }else if(state.selectedTab == SearchTabType.discover){
                                    searchBloc.add(
                                        GetPostsSearch(value));
                                  }else if(state.selectedTab == SearchTabType.tags){
                                    searchBloc.add(
                                        GetTagsSearch(value));
                                  }
                                }else{
                                  if(state.selectedTab == SearchTabType.accounts){
                                  searchBloc.add(LoadRecentSearchesEvent());
                                  }if(state.selectedTab == SearchTabType.tags){
                                    searchBloc.add(
                                        LoadRecentTagsSearchesEvent());
                                  }else{
                                    searchBloc.add(ClearSearchEvent());
                                  }
                                }
                              },
                              onChanged: (value){
                                if(value.isNotEmpty&&searchCtl.text.isNotEmpty) {

                                  if(state.selectedTab == SearchTabType.accounts){
                                    searchBloc.add(
                                        GetAccountsEvent(value));
                                  }else if(state.selectedTab == SearchTabType.discover){
                                    searchBloc.add(
                                        GetPostsSearch(value));
                                  }else if(state.selectedTab == SearchTabType.tags){
                                    searchBloc.add(
                                        GetTagsSearch(value));
                                  }
                                }else{
                                  if(state.selectedTab == SearchTabType.accounts){
                                    searchBloc.add(LoadRecentSearchesEvent());
                                  }else if(state.selectedTab == SearchTabType.tags){
                                    searchBloc.add(LoadRecentTagsSearchesEvent());
                                  }else{
                                    searchBloc.add(ClearSearchEvent());
                                  }
                                }
                              },
                              style: TextStyle(color: Colors.black,fontSize: width*0.042,fontWeight: FontWeight.bold),
                              decoration: InputDecoration(
                                hintText: 'Search.......',
                                hintStyle: TextStyle(fontSize: width*0.04,color: Colors.grey,fontWeight: FontWeight.bold),
                                border: InputBorder.none,
                                prefixIcon: Icon(IconBroken.search_,size: width*0.065,color: Colors.black,),
                                suffixIcon: IconButton(onPressed: () {
                                  searchCtl.clear();
                                  FocusScope.of(context).unfocus();
                                  searchBloc.add(ClearSearchEvent());
                                  if(state.selectedTab == SearchTabType.accounts){
                                    searchBloc.add(LoadRecentSearchesEvent());
                                  }
                                  if(state.selectedTab == SearchTabType.tags){
                                    searchBloc.add(LoadRecentTagsSearchesEvent());
                                  }
                                },
                                icon: Icon(Icons.clear,size: width*0.065,color: Colors.black,)),
                                contentPadding: EdgeInsets.symmetric(vertical: height*0.015),
                              ),
                            ),
                          ),

                          Padding(
                            padding:  EdgeInsets.symmetric(vertical: height*0.035),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Padding(
                                  padding:  EdgeInsets.only(right:width*0.035),
                                  child: buildTab("Discover", state.selectedTab == SearchTabType.discover,context,width,height,SearchTabType.discover),
                                ),
                                Padding(
                                  padding:  EdgeInsets.only(right:width*0.035),
                                  child: buildTab("Accounts", state.selectedTab == SearchTabType.accounts,context,width,height,SearchTabType.accounts),
                                ),
                                buildTab("Tag",  state.selectedTab == SearchTabType.tags,context,width,height,SearchTabType.tags),
                              ],
                            ),
                          ),

                          if (state.selectedTab == SearchTabType.accounts&&isRecent &&
                              state.recentAccountsSearches.isNotEmpty) ...
                          [

                            Padding(
                              padding:  EdgeInsets.symmetric( vertical: height*0.01),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Recent", style: TextStyle(color:Colors.black,fontSize:width*0.045,fontWeight: FontWeight.bold)),
                                  GestureDetector(onTap:(){
                                    searchBloc.add(ClearRecentSearchesEvent());
                                  }
                                      ,child: Text("Clear All", style: TextStyle(color:Colors.teal,fontSize:width*0.038,fontWeight: FontWeight.w100))),
                                ],
                              ),
                            ),
                          ],
                          if (state.selectedTab == SearchTabType.tags&&isTagRecent &&
                              state.recentTagsSearches.isNotEmpty) ...
                          [
                            Padding(
                              padding:  EdgeInsets.symmetric( vertical: height*0.01),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Recent", style: TextStyle(color:Colors.black,fontSize:width*0.045,fontWeight: FontWeight.bold)),
                                  GestureDetector(onTap:(){
                                    searchBloc.add(ClearRecentTagsSearchesEvent());
                                  }
                                      ,child: Text("Clear All", style: TextStyle(color:Colors.teal,fontSize:width*0.038,fontWeight: FontWeight.w100))),
                                ],
                              ),
                            ),
                          ],
                          Expanded(
                            child:state.selectedTab == SearchTabType.accounts? buildAccountsList(context:  context,user: user,width: width,isRecent: isRecent,searchBloc: searchBloc,searchCtl: searchCtl,state: state,usersToShow: usersToShow): state.selectedTab == SearchTabType.discover?buildPostsList(context, state.posts, width, height,user):buildTagsList( context,tagsToShow,width,isTagRecent,searchBloc,searchCtl,state),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

}

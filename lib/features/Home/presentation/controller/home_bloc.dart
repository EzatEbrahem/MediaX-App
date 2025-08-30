import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Chats/chats_screen.dart';
import '../../../Post/presentation/screens/feeds_screen.dart';
import '../../../Profile/Presentation/screens/profile_screen.dart';
import '../../../Search/presentation/screens/search_screen.dart';
import 'home_event.dart';
import 'home_states.dart';

class HomeBloc extends Bloc<HomeEvent,HomeStates>{
  HomeBloc():super(  HomeStates(listOfHomeDescriptions: [FeedsScreen(),ChatsScreen(),SearchScreen(),ProfileScreen()], )){
    on<NavigationHomeEvent>((event,emit){
      emit(state.copyWith(currentIndex: event.index));
    });
  }

}
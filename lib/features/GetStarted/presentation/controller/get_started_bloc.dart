import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/core/network/cache_helpher.dart';
import 'get_started_event.dart';
import 'get_started_states.dart';

class GetStartedBloc extends Bloc<GetStartedEvent,GetStartedStates>{
  GetStartedBloc():super(const GetStartedStates()){
    on<GetStartedNextEvent>((event,emit){
      if(event.index==2){
        CacheHelper.saveData(key: 'isSkipped', value: true);
      }
      emit(state.copyWith(indexGetStarted: event.index));
    });
  }

}
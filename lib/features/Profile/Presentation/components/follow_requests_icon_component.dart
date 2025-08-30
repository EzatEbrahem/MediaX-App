import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/features/Profile/Presentation/controller/profile_bloc.dart';
import 'package:social_app/features/Profile/Presentation/controller/profile_states.dart';
import 'package:social_app/shared/widget/icon_broken.dart';

class FollowRequestsIconComponent extends StatelessWidget {
  const FollowRequestsIconComponent({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      buildWhen: (previous, current) => previous.inComingFollowRequests!=current.inComingFollowRequests,
      builder: (context, state) {
        final requestsCount = state.inComingFollowRequests.length;
        return Stack(
          alignment: Alignment.bottomCenter,
          children: [
            if(requestsCount==0)...[
              Icon(IconBroken.User1,color: Colors.black,),
            ]else...[
              Badge(
                backgroundColor: Colors.teal,
                label: Text(requestsCount > 9 ? '9+' : requestsCount.toString(),),
                child: Icon(IconBroken.User1,color: Colors.black,),
              ),
            ]


          ],
        );
      },
    );
  }
}

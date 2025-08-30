import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:social_app/core/utils/enums.dart';
import 'package:social_app/features/Home/presentation/screens/home.dart';
import 'package:social_app/features/Post/presentation/controller/post_bloc.dart';
import 'package:social_app/features/Post/presentation/controller/post_events.dart';
import 'package:social_app/features/Post/presentation/controller/post_states.dart';
import 'package:social_app/shared/widget/show_app_toast_widget.dart';

import '../../../../core/network/controller/connection_bloc.dart';
import '../../../../shared/widget/icon_broken.dart';
import '../../../Authentication/Data/models/user_model.dart';


class CreatePostScreen extends StatelessWidget {
  var textController=TextEditingController();
   CreatePostScreen({super.key});

  @override
  Widget build(BuildContext context) {
    BlocProvider.of<PostBloc>(context).add(RemoveImageForPostEvent());
    final box = Hive.box<UserDataModel>('userBox');
    final user = box.get('user')!;
    return  BlocListener<PostBloc,PostState>(
      listenWhen: (previous, current) => previous.postStates!=current.postStates,
      listener: (context, state) {
        if(state.postStates==PostStates.posted){
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (builder)=>HomeScreen(index: 0,)), (predicate)=>false);
          showAppToast('Your post has been published successfully.', context);
        }
        if(state.postStates==PostStates.error){
          showAppToast('Your post was not published. Try again.', context);
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (builder)=>HomeScreen(index: 0,)), (predicate)=>false);
        }
      },
      child: BlocBuilder<PostBloc,PostState>(
        buildWhen: (previous, current) => previous.imagePostStates!=current.imagePostStates,
        builder: (BuildContext context, PostState state) => LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final width=constraints.maxWidth;
            final height=constraints.maxHeight;
            return Scaffold(
              backgroundColor: Theme.of(context).primaryColor,
              appBar: AppBar(
                centerTitle: true,
                backgroundColor: Theme.of(context).primaryColor,
                leading: IconButton(onPressed: (){
                  Navigator.pop(context);},icon: Icon(IconBroken.Arrow___Down,color: Colors.white,size: width*0.065,)),
                title: Text('Create New Post',
                  style: TextStyle(color: Colors.white, fontSize: width*0.046,fontWeight: FontWeight.bold),
                ),
                actions: [
                  TextButton(
                      onPressed: () {
                        final content = textController.text;
                        final postImage = state.selectedPostImage;
                        if(content.isEmpty&&postImage==null){
                          showAppToast('Post is empty. Write anything', context);
                          return;
                        }if(!context.read<ConnectionBlocs>().state.isConnected){
                          showAppToast('Connection is lost', context);
                          return;
                        }
                        BlocProvider.of<PostBloc>(context).add(AddPostEvent(content, postImage));
                        textController.clear();
                        BlocProvider.of<PostBloc>(context).add(RemoveImageForPostEvent());
                      },

                      child: Text('Share',style: TextStyle(color: Colors.white70,fontSize: width*0.037,fontWeight: FontWeight.bold),))],
              ),
              body: Padding(
                padding:  EdgeInsets.only(top: width*0.035),
                child: Container(
                  width:double.infinity ,
                  height: double.infinity ,
                  padding:  EdgeInsets.symmetric(vertical:height*0.025,horizontal:width*0.06 ),
                  decoration: BoxDecoration(color: Colors.white,borderRadius: BorderRadius.vertical(top: Radius.circular(width*0.08))),
                  child: SingleChildScrollView(
                    physics: BouncingScrollPhysics(),
                    child: Column(
                        children: [
                          Row(
                            children: [
                              Padding(
                                padding:  EdgeInsets.only(right: width*0.04),
                                child: CircleAvatar(
                                  backgroundImage: NetworkImage(
                                      user.profile),
                                  radius: width*0.065,
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(user.name,
                                      style:TextStyle(color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: width*0.043,
                                      ),
                                    ),
                                    Text('Public',style:
                                    TextStyle(color: Colors.black54,
                                      fontWeight: FontWeight.bold,
                                      fontSize: width*0.032,
                                    ),),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding:  EdgeInsets.only(top: height*0.005),
                            child: SizedBox(
                              height: height/3,
                              child: TextFormField(
                                controller: textController,
                                style: TextStyle(fontSize: width*0.037,height: height*0.002),
                                maxLines: 1000000,cursorColor: Colors.black,cursorHeight: height*0.025,
                                decoration: InputDecoration(
                                  hintText: 'What is on your mind ........',
                                  hintStyle: TextStyle(fontSize: width*0.037,color: Colors.grey),
                                  border:InputBorder.none ,
                                ),
                              ),
                            ),
                          ),

                        if(state.imagePostStates==ImagePostStates.selected)...[
                          Padding(
                            padding:  EdgeInsets.only(top:height*0.02),
                            child: Stack(
                              alignment: AlignmentDirectional.topEnd,
                              children: [
                                Container(
                                  width: double.infinity,
                                  height: height*0.3,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadiusDirectional.circular(width*0.05),
                                    image: DecorationImage(
                                        image:FileImage(state.selectedPostImage!),
                                        fit: BoxFit.cover
                                    ),
                                  ),),
                                Padding(
                                  padding:  EdgeInsets.all(width*0.025),
                                  child: CircleAvatar(
                                    radius: width*0.04,
                                    backgroundColor: Colors.white38,
                                    child: IconButton(
                                      onPressed: (){
                                        BlocProvider.of<PostBloc>(context).add(RemoveImageForPostEvent());
                                      },
                                      icon: Icon(
                                        Icons.close,
                                        color: Colors.black,
                                        size:width*0.04 ,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: height*0.03,),
                        ],
                          if(state.imagePostStates!=ImagePostStates.selected)...[
                          SizedBox(height: height/2.9,),
                            ],
                          TextButton(
                            style: ButtonStyle(
                              shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                                  RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(width*0.08),
                                      side: BorderSide(color: Colors.grey,width: 2)
                                  )
                              ),
                            ),
                            onPressed: (){
                              context.read<PostBloc>().add(SelectImageForPostEvent());
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Icon(IconBroken.image2,color: Theme.of(context).primaryColor,size: width*0.05,),
                                SizedBox(width: width*0.015,),
                                Text('Add Photo',style: TextStyle(color: Theme.of(context).primaryColor,fontSize: width*0.036,fontWeight: FontWeight.bold),)
                              ],
                            ),
                          ),

                        ]
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:social_app/core/network/controller/connection_bloc.dart';
import 'package:social_app/core/network/controller/connection_state.dart';
import 'package:social_app/core/usecase/base_usecase.dart';
import 'package:social_app/core/utils/enums.dart';
import 'package:social_app/features/Profile/Presentation/controller/profile_events.dart';
import 'package:social_app/shared/widget/base_screen.dart';
import 'package:social_app/shared/widget/show_app_dialog_widget.dart';
import 'package:social_app/shared/widget/show_app_toast_widget.dart';

import '../../../../core/network/check_network.dart';
import '../../../../shared/widget/icon_broken.dart';
import '../../../../shared/widget/text_form_field_component.dart';
import '../../../Authentication/Data/models/user_model.dart';
import '../../../Authentication/Domain/entities/user_entities.dart';
import '../../../Home/presentation/screens/home.dart';
import '../controller/profile_bloc.dart';
import '../controller/profile_states.dart';

class EditProfileScreen extends StatelessWidget {
   EditProfileScreen({super.key});
  final nameController = TextEditingController();
  final bioController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  late  UserData user;
  @override
  Widget build(BuildContext context) {
    final profBloc=BlocProvider.of<ProfileBloc>(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width=constraints.maxWidth;
        final height=constraints.maxHeight;
        return  BlocBuilder<ConnectionBlocs,ConnectionStates>(
          builder: (context, state) => Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              centerTitle: true,
              backgroundColor: Theme.of(context).primaryColor,
              leading: IconButton(onPressed: (){
                profBloc.add(ClearEditProfileEvent());
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (builder)=>HomeScreen(index: 3,)), (predicate)=>false);
              },icon: Icon(IconBroken.Arrow___Down,color: Colors.white,size: width*0.07,)),
              title: Text('Edit Profile',style: TextStyle(color: Colors.white,fontSize: width*0.05,fontWeight: FontWeight.bold),),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right:  8.0),
                  child: TextButton(
                      onPressed: (){
                        if(!state.isConnected){
                          showAppToast('Connection still lost', context);
                          return;
                        }
                        if (formKey.currentState!.validate()) {
                          profBloc.add(
                            UpdateUserEvent(
                                UpdateUserDataParameters(profileImage:profBloc.state.profileImage ,coverImage:profBloc.state.coverImage ,name:nameController.text ,bio:bioController.text )
                            ),
                          );
                        }
                      },
                      child: Text('Save',style: TextStyle(color:Colors.black,fontWeight: FontWeight.bold,fontSize: width*0.04),)),
                )
              ],
            ),
            body:!state.isConnected? Container(
              width:double.infinity ,
              height: double.infinity ,
              padding:  EdgeInsets.symmetric(vertical:height*0.01,horizontal:width*0.01 ),
              decoration: BoxDecoration(color: Colors.white,borderRadius: BorderRadius.vertical(top: Radius.circular(width*0.08))),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      "assets/no_connection.jpg",
                      width: double.infinity,
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        final service = InternetConnectionService();
                        final isConnected = await service.checkNow();
                        if (!isConnected) {
                          showAppToast('Still no connection', context);
                        }
                      },
                      child:  Text("Retry",style: TextStyle(color:Theme.of(context).primaryColor,fontWeight: FontWeight.bold),),
                    ),
                  ],
                ),
              ),
            ): BaseScreen(
              onInit:() {
                final box = Hive.box<UserDataModel>('userBox');
                user = box.get('user')!;
                nameController.text = user.name;
                bioController.text = user.bio;

              } ,
              onDispose: () {
                nameController.dispose();
                bioController.dispose();
              },
              builder: (context) =>  BlocListener<ProfileBloc, ProfileState>(
                listenWhen: (previous, current) => previous.profileStates!=current.profileStates,
                listener: (context, state) {
                  if (state.profileStates== ProfileStates.loaded) {
                    showAppToast('Profile updated successfully', context);
                  } else if (state.profileStates== ProfileStates.error) {
                    showAppDialog(context: context, message: 'Failed to update profile. Try again');
                  }
                },child: BlocBuilder<ProfileBloc, ProfileState>(
                  buildWhen:(previous, current) => previous.imageCoverStates!=current.imageCoverStates||
                      previous.imageProfileStates!=current.imageProfileStates||previous.profileStates!=current.profileStates,
                  builder: (context, state) => Padding(
                    padding:  EdgeInsets.all(width*0.02),
                    child: Form(
                      key: formKey,
                      child: SingleChildScrollView(
                        physics: BouncingScrollPhysics(),
                        child: Column(
                          children: [
                            if(state.profileStates== ProfileStates.loading)...[
                              LinearProgressIndicator(minHeight: 3,color: Colors.teal[900],),
                              SizedBox(height: height*0.01,),
                            ],
                            SizedBox(
                              height:height*0.35 ,
                              child: Stack(
                                alignment: AlignmentDirectional.bottomCenter,
                                children: [
                                  Align(
                                    alignment: AlignmentDirectional.topCenter,
                                    child: Stack(
                                      alignment: AlignmentDirectional.topEnd,
                                      children: [
                                        Container(
                                          width: double.infinity,
                                          height:height*0.25,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.only(
                                              topLeft:Radius.circular(width*0.05) ,
                                              topRight: Radius.circular(width*0.05),
                                            ),
                                            image: DecorationImage(
                                                image:(state.coverImage==null) ? NetworkImage(
                                                    user.cover):FileImage(File(state.coverImage!.path))as ImageProvider,
                                                fit: BoxFit.cover
                                            ),
                                          ),),
                                        Padding(
                                          padding:  EdgeInsets.all(width*0.02),
                                          child: CircleAvatar(
                                            radius: width*0.05,
                                            backgroundColor: Colors.white24,
                                            child: IconButton(
                                              onPressed: (){
                                                BlocProvider.of<ProfileBloc>(context).add(PickCoverImageEvent());
                                              },
                                              icon: Icon(
                                                IconBroken.Camera,
                                                color: Colors.black,
                                                size:width*0.06 ,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Stack(
                                    alignment: AlignmentDirectional.bottomEnd,
                                    children: [
                                      CircleAvatar(
                                        backgroundColor: Theme.of(context).primaryColor,
                                        radius: width*0.21,
                                        child: CircleAvatar(
                                          backgroundImage:(state.profileImage==null) ? NetworkImage(
                                              user.profile):FileImage(File(state.profileImage!.path))as ImageProvider,
                                          radius: width*0.2,
                                        ),
                                      ),
                                      CircleAvatar(
                                        radius:  width*0.05,
                                        backgroundColor: Colors.black12,
                                        child: IconButton(
                                          onPressed: (){
                                            BlocProvider.of<ProfileBloc>(context).add(PickProfileImageEvent());
                                          },
                                          icon: Icon(
                                            IconBroken.Camera,
                                            color: Colors.black,
                                            size: width*0.06 ,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            Padding(
                              padding:  EdgeInsets.symmetric(vertical: height*0.055,horizontal: width*0.03),
                              child: buildTextField(
                                 helperText:'Name should be more than 4 and less than 16 character' ,
                                width:width ,
                                controller:nameController ,icon:IconBroken.user1 ,iconButton:IconButton(onPressed: ()=>nameController.clear(), icon: Icon(IconBroken.close_Square)) ,
                                hint:'Name' ,
                                obscureText:false,
                                keyboardType:TextInputType.name ,
                                validator: (String? value){
                                  if(value==null||value.isEmpty){
                                    return('Name must be not empty');
                                  }if(value.length<5 ||value.length>15) {
                                    return 'Name should be more than 4 and less than 16 character';
                                  }
                                  return null;
                                  },
                              ),
                            ),
                            Padding(
                              padding:  EdgeInsets.symmetric(horizontal: width*0.03),
                              child: buildTextField(
                                helperText:'Enter your bio',
                                width:width ,
                                controller:bioController ,icon:IconBroken.info_Circle ,iconButton:IconButton(onPressed: ()=>bioController.clear(), icon: Icon(IconBroken.close_Square)) ,
                                hint:'Bio' ,
                                obscureText:false,
                                keyboardType:TextInputType.name ,
                                validator: (String? value){
                                  if(value!.isEmpty){
                                    return('Bio must be not empty');
                                  }
                                  return null;
                                  },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }
    ) ;
  }
}

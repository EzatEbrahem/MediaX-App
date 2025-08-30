import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/core/network/controller/connection_bloc.dart';
import 'package:social_app/features/Authentication/Presentation/screens/sign_up_screen.dart';
import 'package:social_app/shared/widget/show_app_dialog_widget.dart';
import '../../../../core/utils/enums.dart';
import '../../../../shared/widget/show_app_toast_widget.dart';
import '../../../Home/presentation/screens/home.dart';
import '../components/sign_in_form_component.dart';
import '../controller/authentication_bloc.dart';
import '../controller/authentication_event.dart';
import '../controller/authentication_state.dart';

class SignInScreen extends StatelessWidget {
   const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    BlocProvider.of<AuthenticationBloc>(context).add(CheckBiometricSupportEvent());
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final width=constraints.maxWidth;
        final height=constraints.maxHeight;
        return Scaffold(
          backgroundColor: Theme.of(context).primaryColor,
          appBar: AppBar(
            iconTheme: IconThemeData(color: Colors.white,),
            title: Text(
              'Login Account',
              style: TextStyle(color: Colors.white, fontSize: width*0.054,fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
            backgroundColor: Theme.of(context).primaryColor,
          ),
          body: Container(
            margin: EdgeInsets.only(top: height*0.025),
            height: double.infinity,
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: width*0.045,  vertical: height*0.03),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(width*0.08))),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(bottom: height*0.01),
                  child: Text('Welcome back', style: TextStyle(fontSize:width*0.1,fontWeight: FontWeight.bold)),
                ),
                Padding(
                  padding: EdgeInsets.only(bottom: height*0.02),
                  child: Text(
                    'Login to your Account to keep exploring amazing destinations around the world!',
                    style: TextStyle(color: Colors.grey, fontSize: width*0.039,fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: SafeArea(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          SignInFormComponent(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding:  EdgeInsets.only(bottom: height*0.02),
                                child: Text("Create new account? ",style: TextStyle(fontSize: width*0.039,fontWeight: FontWeight.bold),),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (builder)=>SignUpScreen()), (Route)=>false);
                                },
                                child:  Text(
                                  "Sign up",
                                  style: TextStyle(
                                      color: Theme.of(context).primaryColor,
                                      fontSize:width*0.039,fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding:  EdgeInsets.symmetric(vertical: height*0.01),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(width:width*0.2 ,height:height*0.0025,color: Colors.grey,),
                                Padding(
                                  padding:  EdgeInsets.symmetric(horizontal: width*0.035),
                                  child: Text('Or sign in by',style: TextStyle(color: Colors.black,fontSize: width*0.035,fontWeight: FontWeight.bold),),
                                ),
                                Container(width:width*0.2 ,height:height*0.0025,color: Colors.grey,),
                              ],),
                          ),
                          BlocListener<AuthenticationBloc,AuthenticationState>(
                            listenWhen: (previous, current) => previous.signInAuthenticationState!=current.signInAuthenticationState||previous.userData!=current.userData,
                            listener: (context, state) {
                              if(state.signInAuthenticationState==SignInAuthenticationState.googleError){
                                showAppDialog(context: context, message: state.signInAuthenticationErrorMessage);
                              }
                              if(state.signInAuthenticationState==SignInAuthenticationState.google&&state.userData!=null){
                                showAppToast("Welcome back ${state.userData?.name}💚", context);
                                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (builder)=>HomeScreen(index: 0,)), (Route)=>false);
                              }
                            } ,
                            child: Padding(
                             padding:  EdgeInsets.symmetric(vertical:width*0.02 ),
                              child: GestureDetector(onTap: (){
                                if(!BlocProvider.of<ConnectionBlocs>(context).state.isConnected){
                                  showAppToast('Connection still lost', context);
                                  return;
                                }
                                BlocProvider.of<AuthenticationBloc>(context).add(SignInWithGoogleEvent());
                              },child: Image(image:AssetImage('assets/google.png',),width: width*0.13,height: height*0.06,)),
                            ),
                          ),

                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

        );
      },
    );
  }
}

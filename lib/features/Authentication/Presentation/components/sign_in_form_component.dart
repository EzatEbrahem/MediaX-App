import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:social_app/core/utils/enums.dart';
import 'package:social_app/features/Authentication/Presentation/components/finger_print_dialog_widget.dart';
import 'package:social_app/features/Authentication/Presentation/components/sign_in_form_data.dart';
import 'package:social_app/shared/widget/base_screen.dart';
import 'package:social_app/shared/widget/show_app_dialog_widget.dart';
import 'package:social_app/shared/widget/show_app_toast_widget.dart';
import '../../../../core/network/controller/connection_bloc.dart';
import '../../../../shared/widget/icon_broken.dart';
import '../../../../shared/widget/text_form_field_component.dart';
import '../../../Home/presentation/screens/home.dart';
import '../../Domain/repository/base_authentication_repository.dart';
import '../controller/authentication_bloc.dart';
import '../controller/authentication_event.dart';
import '../controller/authentication_state.dart';
import '../screens/reset_password_otp_verification_screen.dart';

class SignInFormComponent extends StatelessWidget {
  SignInFormComponent({super.key, });
     late  SignInFormData signInFormData=SignInFormData();
  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      onInit:() {
      } ,
      onDispose:() {
        signInFormData.clear();
        signInFormData.dispose();
      } ,
      builder: (context) =>  BlocConsumer<AuthenticationBloc,AuthenticationState>(
        buildWhen:(previous, current) =>  previous.showLoginPassword!=current.showLoginPassword ||
            previous.signInAuthenticationState!=current.signInAuthenticationState||
            previous.resetPasswordAuthenticationState!=current.resetPasswordAuthenticationState||
            previous.isBiometricSupported != current.isBiometricSupported||current.fingerprintAuthStatus!=previous.fingerprintAuthStatus,
        listenWhen: (previous, current) => previous.signInAuthenticationState!=current.signInAuthenticationState||
            previous.resetPasswordAuthenticationState!=current.resetPasswordAuthenticationState||previous.userData!=current.userData||
            previous.fingerprintAuthStatus != current.fingerprintAuthStatus||previous.localDataState!=current.localDataState,
        builder: (BuildContext context, state) =>LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final width=constraints.maxWidth;
            return Form(
              key: signInFormData.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildTextField(
                    helperText:'Should be valid Gmail and contain \'@gmail.com\'' ,
                    onFieldSubmitted:(_)=>FocusScope.of(context).requestFocus(signInFormData.passwordNode) ,
                    focusNode: signInFormData.emailNode,
                    width: width,
                    iconButton: IconButton(onPressed: (){signInFormData.emailController.clear();},
                        icon: Icon(IconBroken.close_Square,color: Colors.black,size: width*0.065,)),
                    keyboardType: TextInputType.emailAddress,
                    controller: signInFormData.emailController,
                    hint: "Enter your email address",
                    icon: IconBroken.messege,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Email is required";
                      }
                      final emailRegex = RegExp(
                        r'^[\w\.\-+]+@([\w\-]+\.)+[a-zA-Z]{2,}$',
                      );
                      if (!emailRegex.hasMatch(value)) {
                        return 'Invalid email';
                      }
                      return null;
                    },
                  ),
                  Padding(
                    padding:EdgeInsets.only(top: 30.r,bottom: 15.r),
                    child: buildTextField(
                      helperText:'Enter correct password.' ,
                      onFieldSubmitted:(_)=>FocusScope.of(context).unfocus() ,
                      focusNode: signInFormData.passwordNode,
                      width: width,
                      iconButton: IconButton(onPressed: (){(context.read<AuthenticationBloc>().add(ShowLoginPasswordEvent()));},
                          icon: state.showLoginPassword?Icon(IconBroken.unvisible,color: Colors.black,size: width*0.065,):Icon(IconBroken.eye_,color: Theme.of(context).primaryColor,size: width*0.065,)),
                      keyboardType: TextInputType.visiblePassword,
                      controller: signInFormData.passwordController,
                      hint: "Enter password",
                      icon: IconBroken.lock,
                      obscureText: state.showLoginPassword,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Align(
                        alignment: Alignment.topRight,
                        child: TextButton(
                            onPressed: (){
                              final email=signInFormData.emailController.text;
                              final emailRegex = RegExp(
                                r'^[\w\.\-+]+@([\w\-]+\.)+[a-zA-Z]{2,}$',
                              );

                              if(email.isNotEmpty&& emailRegex.hasMatch(email)){
                                if(!BlocProvider.of<ConnectionBlocs>(context).state.isConnected){
                                  showAppToast('Connection still lost', context);
                                  return;
                                }
                                BlocProvider.of<AuthenticationBloc>(context).add(ForgetPasswordEvent(email));
                              }
                            },
                            child: Text('Forget Password ?',style: TextStyle(fontSize: width*0.041,fontWeight: FontWeight.bold),)),
                      ),
                      if (state.isBiometricSupported&&state.localData!=null)...[
                        TextButton.icon(onPressed: (){
                          signInFormData.emailController.clear();
                          signInFormData.passwordController.clear();
                          if(state.localData!=null){
                          if(state.localData!.email!=null&&state.localData!.email!.isNotEmpty) {
                            if(!BlocProvider.of<ConnectionBlocs>(context).state.isConnected){
                              showAppToast('Connection still lost', context);
                              return;
                            }
                            context.read<AuthenticationBloc>().add(SignInWithFingerprintEvent());
                          } else {
                            showAppToast('No fingerprint data stored', context);
                          }
                          }else{
                            showAppToast('No fingerprint data stored', context);
                          }
                        },
                          label:Text('Sign in with Fingerprint ?',
                            style: TextStyle(color: Colors.black,fontSize: width*0.041,fontWeight: FontWeight.bold),) ,
                          icon:Icon(Icons.fingerprint,color: Theme.of(context).primaryColor,size: width*0.11,) ,),
                      ]

                    ],
                  ),
                  Padding(
                    padding:  EdgeInsets.only(top: 20.r,bottom: 20.r),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                        Theme.of(context).primaryColor,
                        padding: EdgeInsets.symmetric(
                          vertical: 16.r,
                          horizontal: width*0.06,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(width*0.05),
                        ),
                        elevation: 5,
                      ),
                      onPressed: () {
                        if (signInFormData.formKey.currentState!.validate()) {
                          if(!BlocProvider.of<ConnectionBlocs>(context).state.isConnected){
                            showAppToast('Connection still lost', context);
                            return;
                          }
                          BlocProvider.of<AuthenticationBloc>(context).add(SignInWithEmailAndPasswordEvent(SignInParameters(signInFormData.emailController.text, signInFormData.passwordController.text)));
                        }
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Login',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: width*0.05,
                            ),
                          ),
                          Spacer(),
                          Icon(
                            Icons.arrow_forward_outlined,
                            color: Colors.white,
                            size: width*0.075,
                          ),
                        ],
                      ),
                    ),
                  ),

                ],
              ),
            );
          },
        ),
        listener: (BuildContext context, state) {
          if (state.signInAuthenticationState == SignInAuthenticationState.error) {
           showAppDialog( context: context, message: state.signInAuthenticationErrorMessage.toString());
          }

          else if (state.resetPasswordAuthenticationState == ResetPasswordAuthenticationState.error) {
            showAppDialog( context: context, message: state.resetPasswordAuthenticationErrorMessage.toString());

          }

          else if (state.resetPasswordAuthenticationState == ResetPasswordAuthenticationState.codeSent) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => ResetPasswordOtpVerificationScreen(signInFormData: signInFormData)),
                  (route) => true,
            );
          }
          else if (state.localDataState == LocalDataState.error) {
            showAppDialog( context: context, message: state.localDataErrorMessage.toString());
          }

          else if (state.fingerprintAuthStatus == FingerprintAuthStatus.failure) {

            showAppDialog( context: context, message:state.fingerprintAuthErrorMessage.toString());

          }
          else if (state.isBiometricSupported == false) {
              showAppDialog( context: context, message:state.biometricAuthError.toString());
          }

          else if (state.signInAuthenticationState == SignInAuthenticationState.loaded&&state.userData!=null ) {
                showAppToast("Welcome back ${state.userData?.name}💚", context);
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => HomeScreen(index: 0,)),
                      (route) => false,
                );
            if (state.fingerprintAuthStatus != FingerprintAuthStatus.success &&
                state.isBiometricSupported &&
                (
                    (signInFormData.emailController.text.isNotEmpty &&
                        signInFormData.passwordController.text.isNotEmpty &&
                        (state.localData?.email != signInFormData.emailController.text.trim() ||
                            state.localData?.password != signInFormData.passwordController.text.trim())
                    )
                        ||
                        (state.localData?.email == null || state.localData?.password == null)
                )
            ) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                showEnableFingerprintDialog(context: context, signInFormData: signInFormData);
              });
            }
            }

        },

      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:social_app/core/network/controller/connection_bloc.dart';
import 'package:social_app/core/usecase/base_usecase.dart';
import 'package:social_app/core/utils/enums.dart';
import 'package:social_app/features/Authentication/Presentation/screens/sign_in_screen.dart';
import 'package:social_app/shared/widget/show_app_toast_widget.dart';

import '../../../../shared/widget/icon_broken.dart';
import '../../../../shared/widget/text_form_field_component.dart';
import '../components/sign_in_form_data.dart';
import '../controller/authentication_bloc.dart';
import '../controller/authentication_event.dart';
import '../controller/authentication_state.dart';
class ResetPasswordOtpVerificationScreen extends StatelessWidget {
final SignInFormData signInFormData;

  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _passController = TextEditingController();

  ResetPasswordOtpVerificationScreen({super.key,required this.signInFormData});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthenticationBloc, AuthenticationState>(
      listenWhen: (previous, current) =>previous.resetPasswordAuthenticationState!=current.resetPasswordAuthenticationState ,
      buildWhen: (previous, current) =>previous.resetPasswordAuthenticationState!=current.resetPasswordAuthenticationState||previous.verificationSecondsRemaining!=current.verificationSecondsRemaining ||previous.showResetPassword!=current.showResetPassword,
      listener:(context, state) {
        if(state.resetPasswordAuthenticationState==ResetPasswordAuthenticationState.verified){
          showAppToast("Password reset successfully.Log in now", context);
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (builder)=>SignInScreen()), (Route)=>false);
        } else if(state.resetPasswordAuthenticationState==ResetPasswordAuthenticationState.codeSent){
          showAppToast('OTP code sent', context);
        }
      } ,
      builder: (context, state)  {
        final bloc = context.read<AuthenticationBloc>();
        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final time = '${(state.verificationSecondsRemaining ~/ 60).toString().padLeft(2, '0')}:${(state.verificationSecondsRemaining % 60).toString().padLeft(2, '0')}';

            return Scaffold(
              backgroundColor: Theme.of(context).primaryColor,
              body: SafeArea(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(width * 0.06),
                    child: Container(
                      padding: EdgeInsets.all(width * 0.06),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(50.r),
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: IconButton(
                                onPressed: () => Navigator.pop(context),
                                icon: Icon(Icons.arrow_back_ios, color: Colors.black),
                              ),
                            ),
                            SizedBox(height: height * 0.02),
                            Text(
                              'Create new password',
                              style: TextStyle(
                                  color: Colors.black,
                                  fontSize: width * 0.052,
                                  fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: height * 0.01),
                            Text(
                              'Your new password must be different from previous used passwords',
                              style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: width * 0.036,
                                  fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: height * 0.01),
                            Text(
                              " Your OTP code : [ ${state.emailOtpCode} ] ",
                              style: TextStyle(
                                  color: Colors.grey,
                                  fontWeight: FontWeight.bold,
                                  fontSize: width * 0.033),
                            ),
                            SizedBox(height: height * 0.01),
                            Text(
                              " Your E-mail : ' ${signInFormData.emailController.text} ' ",
                              style: TextStyle(
                                  color: Colors.grey,
                                  fontWeight: FontWeight.bold,
                                  fontSize: width * 0.033),
                            ),
                            SizedBox(height: height * 0.02),
                            PinCodeTextField(
                              appContext: context,
                              length: 6,
                              controller: _otpController,
                              autoFocus: true,
                              animationType: AnimationType.fade,
                              keyboardType: TextInputType.number,
                              cursorColor: Theme.of(context).primaryColor,
                              pinTheme: PinTheme(
                                shape: PinCodeFieldShape.box,
                                borderRadius: BorderRadius.circular(15.r),
                                fieldHeight: 55,
                                fieldWidth: width * 0.11,
                                activeFillColor: Colors.transparent,
                                activeColor: Theme.of(context).primaryColor,
                                selectedColor: Theme.of(context).primaryColor,
                                inactiveColor: Colors.grey,
                                inactiveFillColor: Colors.transparent,
                              ),validator: (value){
                                if(value!.isEmpty||value.length!=6){
                                  return 'Enter Otp code';
                                }
                                return null;
                            },
                              textStyle: TextStyle(
                                  color: Theme.of(context).primaryColor,
                                  fontSize: width * 0.055,
                                  fontWeight: FontWeight.bold),

                            ),
                            Padding(
                              padding:EdgeInsets.only(top: 30.r,bottom: 15.r),
                              child: buildTextField(
                                helperText:'password must not be less than 6 characters.' ,
                                width: width,
                                iconButton: IconButton(onPressed: (){(context.read<AuthenticationBloc>().add(ShowResetPasswordEvent()));},
                                    icon: state.showResetPassword?Icon(IconBroken.unvisible,color: Colors.black,size: width*0.065,):Icon(IconBroken.eye_,color: Theme.of(context).primaryColor,size: width*0.065,)),
                                keyboardType: TextInputType.visiblePassword,
                                controller: _passController,
                                hint: "Enter password",
                                icon: IconBroken.lock,
                                obscureText: state.showResetPassword,

                              ),
                            ),
                            SizedBox(height: height * 0.015),
                            Text(
                              '($time)',
                              style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: width * 0.04,
                                  fontWeight: FontWeight.bold),
                            ),
                            if (state.resetPasswordAuthenticationState==ResetPasswordAuthenticationState.error) ...[
                              SizedBox(height: height * 0.015),
                              Text(state.resetPasswordAuthenticationErrorMessage,
                                  style: TextStyle(
                                      color: Colors.red,
                                      fontSize: width * 0.04,
                                      fontWeight: FontWeight.bold)),
                            ],
                            SizedBox(height: height * 0.03),
                            ElevatedButton(
                              onPressed:  () {
                                if(!BlocProvider.of<ConnectionBlocs>(context).state.isConnected){
                                  showAppToast('Connection still lost', context);
                                  return;
                                }
                                if(_otpController.text.isNotEmpty){
                                  if(_passController.text.isNotEmpty&&isStrongPassword(_passController.text)){
                                    bloc.add(VerifyResetPasswordEvent(
                                        ResetPasswordVerificationParameters(
                                            password: _passController.text,
                                            code: _otpController.text, email: signInFormData.emailController.text)));
                                  }
                                  else{
                                    showAppToast('password must contain a capital letter, a lowercase letter, a number, and a symbol, and its length must not be less than 6 characters.'
                                    , context);
                                  }
                                }
                                },
                              style: ElevatedButton.styleFrom(
                                minimumSize: Size(double.infinity, height * 0.055),
                                backgroundColor: Theme.of(context).primaryColor,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.r)),
                              ),
                              child: state.resetPasswordAuthenticationState==ResetPasswordAuthenticationState.loading
                                  ? CircularProgressIndicator(color: Colors.white)
                                  : Text('Verify',
                                  style: TextStyle(
                                      fontSize: width * 0.041,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold)),
                            ),
                            SizedBox(height: 12),
                            TextButton(
                              onPressed:(){
                                if(state.verificationSecondsRemaining==0){
                                if(!BlocProvider.of<ConnectionBlocs>(context).state.isConnected){
                                  showAppToast('Connection still lost', context);
                                  return;
                                }
                                bloc.add(ForgetPasswordEvent(signInFormData.emailController.text));
                                }
                              },
                              child: Text(
                                'Send Again',
                                style: TextStyle(
                                    color:state.verificationSecondsRemaining==0
                                        ? Theme.of(context).primaryColor
                                        : Colors.grey,
                                    fontWeight: FontWeight.bold,
                                    fontSize: width * 0.035),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },

    );
  }
}

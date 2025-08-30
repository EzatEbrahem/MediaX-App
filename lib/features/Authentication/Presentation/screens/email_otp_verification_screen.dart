import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:social_app/core/utils/enums.dart';
import 'package:social_app/features/Authentication/Presentation/screens/sign_in_screen.dart';
import 'package:social_app/shared/widget/show_app_dialog_widget.dart';
import 'package:social_app/shared/widget/show_app_toast_widget.dart';

import '../../../../core/network/controller/connection_bloc.dart';
import '../components/sign_up_form_data.dart';
import '../controller/authentication_bloc.dart';
import '../controller/authentication_event.dart';
import '../controller/authentication_state.dart';

class EmailOTPVerificationScreen extends StatelessWidget {
  final SignUpFormData signUpFormData;

  final TextEditingController _otpController = TextEditingController();

  EmailOTPVerificationScreen({super.key, required this.signUpFormData,});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthenticationBloc, AuthenticationState>(
      listenWhen: (previous, current) => previous.emailVerificationState!=current.emailVerificationState,
      listener:(context, state) {
        if(state.emailVerificationState==EmailVerificationState.verified){
          showAppDialog(context: context, message: 'Your account has been successfully activated. Log in now.');
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (builder)=>SignInScreen()), (Route)=>false);
        }else if(state.emailVerificationState==EmailVerificationState.error){
          showAppDialog(context: context, message: state.emailVerificationErrorMessage);
        } else if(state.emailVerificationState==EmailVerificationState.codeSent){
          showAppDialog( context: context, message:'The OTP code was sent to this email ( ${signUpFormData.emailController.text.trim()} ). Check your email messages.');

        }
      },
      child: BlocBuilder<AuthenticationBloc, AuthenticationState>(
        buildWhen: (previous, current) => previous.emailVerificationState!=current.emailVerificationState||previous.verificationSecondsRemaining != current.verificationSecondsRemaining,
        builder: (context, state) {
          final bloc = context.read<AuthenticationBloc>();
          final width = MediaQuery.of(context).size.width;
          final height = MediaQuery.of(context).size.height;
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
                            'Verify Email',
                            style: TextStyle(
                                color: Colors.black,
                                fontSize: width * 0.052,
                                fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: height * 0.01),
                          Text(
                            'We have sent a code to your email',
                            style: TextStyle(
                                color: Colors.grey,
                                fontSize: width * 0.036,
                                fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: height * 0.01),
                          Text(
                            '(${signUpFormData.emailController.text} )',
                            style: TextStyle(
                                color: Colors.grey,
                                fontWeight: FontWeight.bold,
                                fontSize: width * 0.037),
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
                            ),
                            textStyle: TextStyle(
                                color: Theme.of(context).primaryColor,
                                fontSize: width * 0.055,
                                fontWeight: FontWeight.bold),
                            onChanged: (code) => bloc.add(EmailOTPChanged(code)),
                          ),
                          SizedBox(height: height * 0.015),
                          Text(
                            '($time)',
                            style: TextStyle(
                                color: Colors.grey,
                                fontSize: width * 0.04,
                                fontWeight: FontWeight.bold),
                          ),
                          if (state.emailVerificationState==EmailVerificationState.error) ...[
                            SizedBox(height: height * 0.015),
                            Text(state.emailVerificationErrorMessage,
                                style: TextStyle(
                                    color: Colors.red,
                                    fontSize: width * 0.04,
                                    fontWeight: FontWeight.bold)),
                          ],
                          SizedBox(height: height * 0.03),
                          ElevatedButton(
                            onPressed:(){
                              if(state.signUpAuthenticationState==SignUpAuthenticationState.preVerify){
                                if(!BlocProvider.of<ConnectionBlocs>(context).state.isConnected){
                                  showAppToast('Connection still lost', context);
                                  return;
                                }
                                bloc.add(EmailOTPVerifyPressed(email: signUpFormData.emailController.text, code: _otpController.text, name:signUpFormData.nameController.text , password: signUpFormData.confirmPasswordController.text, phone: state.selectedCode+signUpFormData.phoneController.text.substring(1)));
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              minimumSize: Size(double.infinity, height * 0.055),
                              backgroundColor: Theme.of(context).primaryColor,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r)),
                            ),
                            child: state.emailVerificationState==EmailVerificationState.loading
                                ? CircularProgressIndicator(color: Colors.white)
                                : Text('Verify',
                                style: TextStyle(
                                    fontSize: width * 0.041,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold)),
                          ),
                          SizedBox(height: 12),
                          TextButton(
                            onPressed: (){
                              if(state.verificationSecondsRemaining==0){
                                if(!BlocProvider.of<ConnectionBlocs>(context).state.isConnected){
                                  showAppToast('Connection still lost', context);
                                  return;
                                }
                                bloc.add(EmailOTPResendPressed(signUpFormData.emailController.text));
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
      ),
    );
  }
}

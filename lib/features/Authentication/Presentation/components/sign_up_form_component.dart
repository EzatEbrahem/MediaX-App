import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:social_app/core/network/controller/connection_bloc.dart';
import 'package:social_app/core/utils/enums.dart';
import 'package:social_app/features/Authentication/Presentation/components/sign_up_form_data.dart';
import 'package:social_app/shared/widget/base_screen.dart';
import '../../../../shared/widget/icon_broken.dart';
import '../../../../shared/widget/show_app_dialog_widget.dart';
import '../../../../shared/widget/show_app_toast_widget.dart';
import '../../../../shared/widget/text_form_field_component.dart';
import '../controller/authentication_bloc.dart';
import '../controller/authentication_event.dart';
import '../controller/authentication_state.dart';
import '../screens/email_otp_verification_screen.dart';

class SignUpFormComponent extends StatelessWidget {
  late SignUpFormData signUpFormData=SignUpFormData();
   SignUpFormComponent({super.key,});

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      onInit:() {
      } ,
      onDispose: () {
        signUpFormData.clear();
        signUpFormData.dispose();
      },
      builder: (context) =>  BlocListener<AuthenticationBloc,AuthenticationState>(
        listenWhen: (previous, current) => previous.signUpAuthenticationState!=current.signUpAuthenticationState,
        listener: (BuildContext context, state) {
          if(state.signUpAuthenticationState==SignUpAuthenticationState.preVerify){
            showAppDialog( context: context, message:'The OTP code was sent to this email ( ${signUpFormData.emailController.text.trim()} ). Check your email messages.');
            Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (builder)=>EmailOTPVerificationScreen(signUpFormData: signUpFormData,)), (Route)=>true);
          }
          if(state.signUpAuthenticationState==SignUpAuthenticationState.error){
            showAppDialog( context: context, message:state.errorSignUpMessage);
          }
        },
        child: BlocBuilder<AuthenticationBloc,AuthenticationState>(
          buildWhen:(previous, current) => previous.showPassword!=current.showPassword||
              previous.showConfirmPassword!=current.showConfirmPassword||
              previous.selectedCode!=current.selectedCode||
              previous.signUpAuthenticationState!=current.signUpAuthenticationState ,
          builder: (BuildContext context, AuthenticationState state)=>LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final width=constraints.maxWidth;
              return Form(
                key: signUpFormData.formKey,
                child: Column(
                  children: [
                    buildTextField(
                      helperText:'Name should be more than 4 and less than 16 character' ,
                      onFieldSubmitted:(_)=>FocusScope.of(context).requestFocus(signUpFormData.emailFocusNode) ,
                      focusNode: signUpFormData.nameFocusNode,
                      width: width,
                      keyboardType: TextInputType.name,
                      iconButton: IconButton(onPressed: (){signUpFormData.nameController.clear();},
                          icon: Icon(IconBroken.close_Square,color: Colors.black,size: width*0.065,)),
                      controller: signUpFormData.nameController,
                      hint: "Enter your full name",
                      icon: IconBroken.user1,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Name is required";
                        }
                        if(value.length<5 ||value.length>15) {
                          return 'Name should be more than 4 and less than 16 character';
                        }
                        return null;
                      },
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 12.r),
                      child: buildTextField(
                        helperText:'Email should be valid' ,
                        onFieldSubmitted:(_)=>FocusScope.of(context).requestFocus(signUpFormData.phoneFocusNode) ,
                        focusNode: signUpFormData.emailFocusNode,
                        width: width,
                        iconButton: IconButton(onPressed: (){
                          signUpFormData.emailController.clear();},
                            icon: Icon(IconBroken.close_Square,color: Colors.black,size: width*0.065,)),
                        keyboardType: TextInputType.emailAddress,
                        controller: signUpFormData.emailController,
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
                            return 'Invalid Email';
                          }
                          return null;
                        },
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 12.r),
                      child: Row(
                        children: [
                          Container(
                            padding:  EdgeInsets.symmetric(
                                horizontal: 10.r
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(18.r),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                borderRadius: BorderRadius.circular(20.r),
                                dropdownColor: Colors.white,
                                value: state.selectedCode,
                                onChanged: ( value) {
                                  if (value != null) {
                                    context.read<AuthenticationBloc>().add(CountryCodeChangedEvent(value));
                                  }
                                },
                                items: state.countries.map((country) {
                                  return DropdownMenuItem<String>(
                                    value: country['code'],
                                    child: Row(
                                      children: [
                                        Text(country['flag']!, style: TextStyle(fontSize: width*0.06)),
                                        SizedBox(width: 6.w),
                                        Text(country['code']!, style: TextStyle(fontSize: width*0.042)),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                          SizedBox(width: width*0.02),
                          Expanded(
                            child: buildTextField(
                              onFieldSubmitted:(_)=>FocusScope.of(context).requestFocus(signUpFormData.passwordFocusNode) ,
                              focusNode: signUpFormData.phoneFocusNode,
                              width: width,
                              iconButton: IconButton(onPressed: (){signUpFormData.phoneController.clear();},
                                  icon: Icon(IconBroken.close_Square,color: Colors.black,size: width*0.065,)),
                              controller: signUpFormData.phoneController,
                              keyboardType: TextInputType.phone,
                              hint: 'Enter your phone number',
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Phone number is required";
                                }
                                if (state.selectedCode == '+20' && value.length != 11) {
                                  return "Enter a valid Egyptian phone number";
                                }
                                if (state.selectedCode == '+966' && value.length != 10) {
                                  return "Enter a valid Saudi phone number";
                                }

                                return null;
                              },
                              icon: IconBroken.call,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding:EdgeInsets.only(top: 12.r),
                      child: buildTextField(
                        helperText:'password must not be less than 6 characters.' ,
                        onFieldSubmitted:(_)=>FocusScope.of(context).requestFocus(signUpFormData.confirmPasswordFocusNode) ,
                        focusNode: signUpFormData.passwordFocusNode,
                        width: width,
                        iconButton: IconButton(onPressed: (){(context.read<AuthenticationBloc>().add(ShowPasswordEvent()));},
                            icon: state.showPassword?Icon(IconBroken.unvisible,color: Colors.black,size: width*0.065,):Icon(IconBroken.eye_,color: Theme.of(context).primaryColor,size: width*0.065,)),
                        keyboardType: TextInputType.visiblePassword,
                        controller: signUpFormData.passwordController,
                        hint: "Enter password",
                        icon: IconBroken.lock,
                        obscureText: state.showPassword,
                        validator: (value) {
                          if (value == null || value.length < 6) {
                            return "Password must be at least 6 characters";
                          }
                          if(!isStrongPassword(value)){
                            return 'Must contain a capital letter, a lowercase letter, a number, and a symbol';
                          }
                          return null;
                        },
                      ),
                    ),
                    Padding(
                      padding:  EdgeInsets.only(top: 12.r),
                      child: buildTextField(
                        onFieldSubmitted:(_)=>FocusScope.of(context).unfocus() ,
                        focusNode: signUpFormData.confirmPasswordFocusNode,
                        width: width,
                        iconButton:IconButton(
                          icon: state.showConfirmPassword ? Icon( IconBroken.unvisible,color: Colors.black,size: width*0.065, ):Icon( IconBroken.eye_,color: Theme.of(context).primaryColor,size: width*0.065, ),
                          onPressed: () {
                            BlocProvider.of<AuthenticationBloc>(context).add(ShowConfirmPasswordEvent());
                          },
                        ),
                        keyboardType: TextInputType.visiblePassword,
                        controller: signUpFormData.confirmPasswordController,
                        hint: "Enter confirm password",
                        icon: IconBroken.lock,
                        obscureText: state.showConfirmPassword,
                        validator: (value) {
                          if (value == null ||value!=signUpFormData.passwordController.text) {
                            return "Confirm password does not match password";
                          }
                          return null;
                        },
                      ),
                    ),
                    Padding(
                      padding:  EdgeInsets.only(top: width*0.03,bottom: width*0.03),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                          Theme.of(context).primaryColor,
                          padding: EdgeInsets.symmetric(
                            vertical: 15.r,
                            horizontal: 20.r,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(width*0.05),
                          ),
                          elevation: 5,
                        ),
                        onPressed: () {
                          if (signUpFormData.formKey.currentState!.validate()) {

                            if(!BlocProvider.of<ConnectionBlocs>(context).state.isConnected){
                              showAppToast('Connection still lost', context);
                              return;
                            }
                            BlocProvider.of<AuthenticationBloc>(context).add(SignUpEvent(
                                signUpFormData.nameController.text,
                                signUpFormData.emailController.text,
                                state.selectedCode+signUpFormData.phoneController.text.substring(1),
                                signUpFormData.confirmPasswordController.text));
                          }
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'Create Account',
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
                              size: width*0.07,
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
        ),
      ),
    );
  }
}

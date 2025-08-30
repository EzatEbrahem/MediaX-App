import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/features/Authentication/Presentation/components/sign_in_form_data.dart';
import '../../../../core/utils/enums.dart';
import '../../../../shared/widget/show_app_toast_widget.dart';
import '../controller/authentication_bloc.dart';
import '../controller/authentication_event.dart';
import '../controller/authentication_state.dart';
Future<void> showEnableFingerprintDialog({required BuildContext context,required SignInFormData signInFormData})  async {
  final email = signInFormData.emailController.text.trim();
  final password = signInFormData.passwordController.text.trim();

  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => BlocProvider.value(
      value: BlocProvider.of<AuthenticationBloc>(context),
      child: BlocListener<AuthenticationBloc, AuthenticationState>(
        listenWhen: (previous, current) =>
        previous.localDataState != current.localDataState,
        listener: (context, state) {
          if (state.localDataState == LocalDataState.stored) {
            showAppToast("Fingerprint activated successfully", context);
            Navigator.pop(context);
          }
        },
        child: showFingerPrintDialog(context: context,
            email: email,
            password: password),
      ),
    ),
  );
}

Widget showFingerPrintDialog({
  required BuildContext context,
  required String email,
  required String password,
}) =>
    LayoutBuilder(
      builder: (context, constraints) {
        final width=constraints.maxWidth;
       return AlertDialog(
         backgroundColor: Colors.black54,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(width * 0.08),
          ),
          title: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.white,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(
                    width * 0.03,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(width * 0.028),
                  child: Image.asset(
                    "assets/logo.png",
                    height: width * 0.089,
                    width: width * 0.089,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(left: width * 0.03),
                child: Text(
                  "Media X",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                    fontSize: width * 0.06,
                  ),
                ),
              ),
            ],
          ),
          content:Text('Do you want to enable fingerprint login for next time?', style:  TextStyle(fontSize: width*0.036,color: Colors.white,fontWeight: FontWeight.bold)),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child:  Text("No",style: TextStyle(color: Theme.of(context).primaryColor, fontSize: width*0.04,fontWeight: FontWeight.bold),),
            ),
            TextButton(
              onPressed: () {
                context.read<AuthenticationBloc>().add(
                  StoreCredentialsEvent(
                    email: email,
                    password: password,
                  ),
                );

              },
              child:  Text("Yes",style: TextStyle(color: Theme.of(context).primaryColor, fontSize: width*0.04,fontWeight: FontWeight.bold),),
            ),
          ],
        );
      },

    );

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

void showAppToast(String message, BuildContext context) {
  FToast fToast = FToast();
  fToast.init(context);

  fToast.showToast(
    child: LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        return Padding(
          padding: EdgeInsets.only(bottom:  width * 0.12),
          child: Container(
            width: width * 0.84,
            padding: EdgeInsets.symmetric(
                horizontal: width * 0.05, vertical: width * 0.03),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(width * 0.08),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              //mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding:  EdgeInsets.only(right: width*0.04),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.white,
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(width * 0.03),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(width * 0.028),
                      child: Image.asset(
                        "assets/logo.png",
                        height: width * 0.075,
                        width: width * 0.075,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                Flexible(
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: width * 0.044,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
    gravity: ToastGravity.BOTTOM,
    toastDuration: const Duration(seconds: 3),
  );
}

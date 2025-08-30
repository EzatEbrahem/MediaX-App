import 'package:flutter/material.dart';

Future<void> showAppDialog({
  required BuildContext context,
  required String message,
}) {
  return showDialog(
    context: context,
    builder: (context) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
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
            content: Text(message, style:  TextStyle(fontSize: width*0.036,color: Colors.white,fontWeight: FontWeight.bold)),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child:  Text(
                  "OK",
                  style: TextStyle(color: Theme.of(context).primaryColor, fontSize: width*0.04,fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

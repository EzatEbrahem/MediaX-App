
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/enums.dart';
import '../controller/search_bloc.dart';
import '../controller/search_events.dart';

Widget buildTab(String text, bool isSelected, context, width, height, SearchTabType tab) {
  final searchBloc = BlocProvider.of<SearchBloc>(context);
  return GestureDetector(
    onTap: () {
      searchBloc.add(ChangeTabEvent(tab));
    },
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: width * 0.046, vertical: height * 0.015),
      decoration: BoxDecoration(
        color: isSelected ? Theme.of(context).primaryColor : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(width * 0.08),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: width * 0.038,
          color: isSelected ? Colors.white : Colors.black45,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  );
}

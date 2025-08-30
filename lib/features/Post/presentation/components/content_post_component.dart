import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/features/Post/presentation/controller/post_bloc.dart';
import 'package:social_app/features/Post/presentation/controller/post_events.dart';
import 'package:social_app/features/Post/presentation/controller/post_states.dart';

import '../../../../core/network/controller/connection_bloc.dart';
import '../../../../shared/widget/show_app_toast_widget.dart';

class ContentPostComponent extends StatelessWidget {
  final String? content;
  final width;
  const ContentPostComponent({super.key, required this.content, required this.width});

  @override
  Widget build(BuildContext context) {
    final words = content!.split(' ');
    return BlocBuilder<PostBloc,PostState>(
      buildWhen: (previous, current) => previous.postStates!=current.postStates,
      builder: (context, state) =>SelectableText.rich(
        TextSpan(
          children:words.map((word) {
            final RegExp tagExp =RegExp(r'^#([\p{L}0-9_]+)$', unicode: true, multiLine: true);
            final isTag = tagExp.allMatches(word).isNotEmpty;
            return TextSpan(
              text: '$word ',
              style: TextStyle(
                fontSize: width * 0.037,
                color: isTag ? Colors.blue : Colors.black,
                fontWeight: FontWeight.bold,
              ),
              recognizer: isTag
                  ? (TapGestureRecognizer()
                ..onTap = () {
                  if(!BlocProvider.of<ConnectionBlocs>(context).state.isConnected){
                    showAppToast('Still connection lost', context);
                    return;
                  }
                  BlocProvider.of<PostBloc>(context).add(GetTagIdByNameEvent(word));
                })
                  : null,
            );
          }).toList(),

        ),
      ),
    );
  }
}

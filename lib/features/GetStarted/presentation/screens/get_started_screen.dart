import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/cache_helpher.dart';
import '../../../Authentication/Presentation/screens/sign_up_screen.dart';
import '../controller/get_started_bloc.dart';
import '../controller/get_started_event.dart';
import '../controller/get_started_states.dart';


class GetStartedScreen extends StatelessWidget {
  const GetStartedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetStartedBloc,GetStartedStates>(
      buildWhen:(previous, current) => previous.indexGetStarted!=current.indexGetStarted ,
      builder:(context, state) =>LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final width=constraints.maxWidth;
          final height=constraints.maxHeight;
          return Scaffold(
            backgroundColor: Colors.white,
            body:Padding(
              padding:  EdgeInsets.only(bottom: height*0.16),
              child: Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.vertical(bottom:Radius.circular(width*0.07) , ),
                    image: DecorationImage(image: AssetImage(state.listOfGetStartedImages[state.indexGetStarted],),fit: BoxFit.cover,)),
                child: Stack(alignment: Alignment.topRight,
                    children: [
                      Padding(
                        padding:  EdgeInsets.symmetric(horizontal:width*0.055),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(state.listOfGetStartedDescriptions[state.indexGetStarted],style: TextStyle(color: Colors.white,fontSize: width*0.082,fontWeight: FontWeight.bold),maxLines: 2,),
                            SizedBox(height:  height*0.031,),
                            Padding(
                              padding:  EdgeInsets.only(bottom: height*0.024),
                              child: Row(
                                children: state.listOfGetStartedDescriptions.asMap().entries.map((entry) {
                                  return Container(
                                    width: width*0.02,
                                    height: height*0.02,
                                    margin:  EdgeInsets.symmetric(horizontal:width*0.011),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: state.indexGetStarted == entry.key
                                          ? Theme.of(context).primaryColor
                                          : Colors.grey.shade700,
                                    ),
                                  );
                                }).toList(),),),],),),
                      Padding(
                        padding:  EdgeInsets.symmetric(vertical: height*0.06,horizontal: width*0.015),
                        child: TextButton(onPressed: ()async{
                          await CacheHelper.saveData(key: 'isSkipped', value: true);
                          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => SignUpScreen()), (Route)=>false);
                        }, child: Text('Skip',style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: width*0.032),)),
                      ),]),),),
            floatingActionButton: Row(
              children: [
                Expanded(child: Padding(
                  padding:  EdgeInsets.symmetric(horizontal: width*0.08,vertical: height*0.01),
                  child: FloatingActionButton(
                    onPressed: (){
                    if(state.indexGetStarted==2){
                      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => SignUpScreen()), (Route)=>false);
                    }else{
                      int index=state.indexGetStarted;
                      index++;
                      BlocProvider.of<GetStartedBloc>(context).add(GetStartedNextEvent(index));
                    }
                  },isExtended: true,child: Padding(
                    padding:  EdgeInsets.symmetric(horizontal: width*0.05),
                    child: Row(children: [Text(state.indexGetStarted<2?'Next':"Get Started",style: TextStyle(color: Colors.white,fontSize: width*0.043,fontWeight: FontWeight.bold),),Spacer(),Icon(Icons.arrow_forward_outlined,color: Colors.white,size: width*0.065,)],),
                  ),),
                )),
              ],
            ),floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
          );
        },
      ),
    );
  }

}

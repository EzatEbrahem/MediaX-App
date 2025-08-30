import 'package:equatable/equatable.dart';

class GetStartedStates extends Equatable{
final int indexGetStarted;
final List<String> listOfGetStartedImages;
final List<String> listOfGetStartedDescriptions;

const GetStartedStates({
   this.indexGetStarted=0,
   this.listOfGetStartedImages=const['assets/1.jpg','assets/2.jpg','assets/3.jpg'],
   this.listOfGetStartedDescriptions=const["Welcome To the Fun Media X",
     "Best Social App to Make New Friends","Enjoy Your Life Every Time, Every Where"]
});
GetStartedStates copyWith({
  int? indexGetStarted,
  List<String>? listOfGetStartedImages,
  List<String>? listOfGetStartedDescriptions,
}){
  return GetStartedStates(
    indexGetStarted:indexGetStarted??this.indexGetStarted ,
    listOfGetStartedDescriptions: listOfGetStartedDescriptions??this.listOfGetStartedDescriptions,
    listOfGetStartedImages:listOfGetStartedImages??this.listOfGetStartedImages ,
  );
}

  @override
  List<Object?> get props =>
      [
    indexGetStarted,
    listOfGetStartedDescriptions,
    listOfGetStartedImages
      ];

}
import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:social_app/core/network/connection_provider.dart';
import 'package:social_app/features/Authentication/Presentation/screens/sign_up_screen.dart';
import 'package:social_app/features/GetStarted/presentation/controller/get_started_bloc.dart';
import 'package:social_app/features/Home/presentation/controller/home_bloc.dart';
import 'package:social_app/features/Home/presentation/screens/home.dart';
import 'package:social_app/features/Post/presentation/controller/post_bloc.dart';
import 'package:social_app/features/Profile/Presentation/controller/profile_bloc.dart';
import 'package:social_app/features/Search/presentation/controller/search_bloc.dart';
import 'package:social_app/features/notifications/Presentations/controller/notification_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timeago/timeago.dart' as timeago;

import 'core/network/cache_helpher.dart';
import 'core/services/firebase_message_service.dart';
import 'core/services/services_locator.dart';
import 'core/utils/custom_timeago_messages.dart';
import 'core/utils/route_observer.dart';
import 'features/Authentication/Data/models/user_model.dart';
import 'features/Authentication/Presentation/controller/authentication_bloc.dart';
import 'features/Authentication/Presentation/controller/authentication_event.dart';
import 'features/GetStarted/presentation/screens/get_started_screen.dart';
import 'features/Post/data/models/offline_post_model.dart';
import 'features/Search/data/models/account_model.dart';
import 'features/Search/data/models/tag_search_model.dart';
void main()async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await FirebaseMessagingService.init();
  await dotenv.load(fileName: ".env");
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );
  await CacheHelper.init();
  bool isSkipped = CacheHelper.getData(key: 'isSkipped') ?? false;
  bool isLoggedIn = CacheHelper.getData(key: 'isLoggedIn') ?? false;
  await Hive.initFlutter();
  Hive.registerAdapter(UserDataModelAdapter());
  Hive.registerAdapter(AccountModelAdapter());
  Hive.registerAdapter(TagSearchModelAdapter());
  Hive.registerAdapter(OfflinePostModelAdapter());
  await Hive.openBox<UserDataModel>('userBox');
  await Hive.openBox<AccountModel>('recent_accounts_searches');
  await Hive.openBox<TagSearchModel>('recent_tags_searches');
  await Hive.openBox<OfflinePostModel>('offline_posts');
  ServicesLocator().init();
  timeago.setLocaleMessages('en_custom', CustomEnglishMessages());
  runApp( ConnectionProvider(child: MyApp(isSkipped: isSkipped,isLoggedIn: isLoggedIn,)));
}
class MyApp extends StatelessWidget {
  final bool isSkipped;
  final bool isLoggedIn;
  const MyApp({super.key,required this.isSkipped,required this.isLoggedIn});


  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(lazy:true,create: (context) =>sl<AuthenticationBloc>()..add(GetStoredCredentialsEvent()),),
        BlocProvider(lazy:true,create: (BuildContext context) =>sl<GetStartedBloc>(),),
        BlocProvider(lazy:true,create: (BuildContext context) =>sl<HomeBloc>(),),
        BlocProvider(lazy:true,create: (BuildContext context) =>sl<PostBloc>(),),
        BlocProvider(lazy:true,create: (BuildContext context) =>sl<SearchBloc>(),),
        BlocProvider(lazy:true,create: (BuildContext context) =>sl<ProfileBloc>(),),
        BlocProvider(lazy:true,create: (BuildContext context) =>sl<NotificationBloc>(),),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context,child){
          return  MaterialApp(
            navigatorObservers: [routeObserver],
            title: 'Flutter Demo',
            theme: ThemeData(
              floatingActionButtonTheme: FloatingActionButtonThemeData(backgroundColor: Color(0xFF3b9678)),
              primaryColor:Color(0xFF3b9678),
              colorScheme: ColorScheme.fromSeed(
                seedColor: Color(0xFF3b9678),
              ),fontFamily: 'Roboto',
            ),
            debugShowCheckedModeBanner: false,
            home: AnimatedSplashScreen(splash: Image.asset('assets/splash.jpg',fit: BoxFit.cover,width: double.infinity,height: double.infinity,),
                splashIconSize: double.infinity,
                splashTransition: SplashTransition.fadeTransition,animationDuration:Duration(seconds: 0),
                nextScreen:isSkipped?isLoggedIn?HomeScreen(index: 0,):SignUpScreen(): GetStartedScreen()),

          );
        }
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:hive/hive.dart';
import '../../../../core/network/controller/connection_bloc.dart';
import '../../../../core/network/controller/connection_state.dart';
import '../../../../shared/widget/base_screen.dart';
import '../../../../shared/widget/icon_broken.dart';
import '../../../Authentication/Data/models/user_model.dart';
import '../../../Authentication/Domain/entities/user_entities.dart';
import '../../../Post/presentation/screens/create_post_screen.dart';
import '../../../Profile/Presentation/components/follow_requests_icon_component.dart';
import '../../../Profile/Presentation/controller/profile_bloc.dart';
import '../../../Profile/Presentation/controller/profile_events.dart';
import '../../../Profile/Presentation/screens/follow_requests_screen.dart';
import '../../../notifications/Presentations/components/notification_icon_component.dart';
import '../../../notifications/Presentations/controller/notification_bloc.dart';
import '../../../notifications/Presentations/controller/notification_events.dart';
import '../../../notifications/Presentations/screens/notifications_screen.dart';
import '../controller/home_bloc.dart';
import '../controller/home_event.dart';
import '../controller/home_states.dart';

class HomeScreen extends StatefulWidget {
  final int index;
  const HomeScreen({super.key, required this.index});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late UserData user;
  bool _initialized = false;
  late HomeBloc homeBloc;
  late NotificationBloc notificationBloc;
  late ProfileBloc profileBloc;
  late List<GButton> navButtons;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    homeBloc = BlocProvider.of<HomeBloc>(context);
    notificationBloc = BlocProvider.of<NotificationBloc>(context);
    profileBloc = BlocProvider.of<ProfileBloc>(context);
  }
  void _initHome(BuildContext context) {
    final box = Hive.box<UserDataModel>('userBox');
    user = box.get('user')!;
     navButtons = [
      const GButton(icon: IconBroken.home, text: 'Home'),
      const GButton(icon: IconBroken.chat, text: 'Chats'),
      const GButton(icon: IconBroken.search_, text: 'Search'),
      GButton(
        leading: CircleAvatar(
          backgroundColor: Colors.black54,
          radius: 15,
          backgroundImage: NetworkImage(user.profile),
        ),
        text: 'Profile', icon: IconBroken.user1,
      ),
    ];

    homeBloc.add(NavigationHomeEvent(widget.index));
    notificationBloc.add(StartNotifications(user.userId));
    notificationBloc.add(LoadNotificationsEvent(user.userId));
    profileBloc.add(
      InitRealtimeEvent(
        currentUserId: user.userId,
        profileUserId: user.userId,
      ),
    );

    _initialized = true;
  }

  void _disposeHome(BuildContext context) {
    notificationBloc.add(StopNotifications());
    _initialized = false;
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ConnectionBlocs, ConnectionStates>(
      listenWhen: (prev, curr) => prev.isConnected != curr.isConnected,
      listener: (context, state) {
        if (state.isConnected && !_initialized) {
          _initHome(context);
        } else if (!state.isConnected && _initialized) {
          _disposeHome(context);
        }
      },
      child: _buildHomeBody(context),
    );
  }

  Widget _buildHomeBody(BuildContext context) {
    final homeBloc = BlocProvider.of<HomeBloc>(context);

    return BaseScreen(
      onInit: () {
        if (BlocProvider.of<ConnectionBlocs>(context).state.isConnected) {
          _initHome(context);
        }
      },
      onDispose: () {
        _disposeHome(context);
      },
      builder: (context) => BlocBuilder<HomeBloc, HomeStates>(
        buildWhen: (previous, current) =>
        previous.currentIndex != current.currentIndex,
        builder: (BuildContext context, state) {
          return LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;
              return Scaffold(
                appBar: AppBar(
                  backgroundColor: Colors.white,
                  title: Text(
                    'Media X',
                    style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontSize: width * 0.07,
                        fontWeight: FontWeight.bold),
                  ),
                  centerTitle: false,
                  actions: [
                    IconButton(
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                  builder: (builder) => CreatePostScreen()),
                                  (Route) => true);
                        },
                        icon: Icon(
                          IconBroken.upload_,
                          color: Colors.black,
                        )),
                    IconButton(
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                  builder: (builder) =>
                                      FollowRequestsScreen()),
                                  (Route) => true);
                        },
                        icon: FollowRequestsIconComponent()),
                    Padding(
                      padding: EdgeInsets.only(right: width * 0.02),
                      child: IconButton(
                          onPressed: () {
                            Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                    builder: (builder) =>
                                        NotificationScreen()),
                                    (Route) => true);
                          },
                          icon: NotificationIcon()),
                    ),
                  ],
                ),
                backgroundColor: Theme.of(context).primaryColor,
                bottomNavigationBar: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 15.0, vertical: 8),
                      child: GNav(
                        rippleColor: Theme.of(context).primaryColor,
                        hoverColor: Colors.black,
                        gap: 10,
                        activeColor: Colors.black,
                        iconSize: width * 0.065,
                        padding: EdgeInsets.symmetric(
                            horizontal: width * 0.055,
                            vertical: height * 0.015),
                        duration: Duration(milliseconds: 900),
                        tabBackgroundColor: Colors.white,
                        color: Colors.white,
                        tabs: navButtons,
                        selectedIndex: state.currentIndex,
                        onTabChange: (index) {
                          homeBloc.add(NavigationHomeEvent(index));
                        },
                      ),
                    ),
                  ),
                ),
                body: Container(
                    width: double.infinity,
                    height: double.infinity,
                    padding: EdgeInsets.only(
                        bottom: height * 0.011,
                        right: width * 0.015,
                        left: width * 0.015),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(width * 0.07)),
                        color: Colors.white),
                    child: state.listOfHomeDescriptions[state.currentIndex]),
              );
            },
          );
        },
      ),
    );
  }
}

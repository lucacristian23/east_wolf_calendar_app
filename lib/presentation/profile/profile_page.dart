
import 'package:east_wolf_calendar_app/app/routing/routes.dart';
import 'package:east_wolf_calendar_app/components.dart/holidays_box.dart';
import 'package:east_wolf_calendar_app/components.dart/stat_bubble.dart';
import 'package:east_wolf_calendar_app/bloc/data_cubit/data_cubit.dart';
import 'package:east_wolf_calendar_app/bloc/login_cubit/login_cubit.dart';
import 'package:east_wolf_calendar_app/bloc/past_data_cubit/past_data_cubit.dart';
import 'package:east_wolf_calendar_app/domain/models/holidays.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  int getTotalDays(List<Holiday> list) {
    return list.fold(
      0,
      (sum, h) => sum + h.endDate.difference(h.startDate).inDays + 1,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () {
               
                 Navigator.pop(context);

                },
        ),
        title: const Text(
          "Profile",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Email',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              BlocBuilder<LoginCubit, LoginState>(
                builder: (context, loginState) {
                  return BlocBuilder<LoginCubit, LoginState>(
  builder: (context, state) {
    return Text(
      state.email ?? 'No email set',
      style: const TextStyle(fontSize: 14, color: Colors.black87),
    );
  },
);
                },
              ),
              const SizedBox(height: 30),
              BlocBuilder<DataCubit, List<Holiday>>(
                builder: (context, holidays) {
                  final daysTook = getTotalDays(holidays);
                  final daysLeft = 21 - daysTook;

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      StatBubble(
                        color: Colors.red,
                        number: daysTook,
                        label: 'Days Took',
                      ),
                      StatBubble(
                        color: Colors.blue,
                        number: daysLeft,
                        label: 'Days Left',
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 30),
              BlocBuilder<DataCubit, List<Holiday>>(
                builder: (context, holidaysFromCubit) {
                  return HolidaysBox(
                    title: 'Future Days Off',
                    data: holidaysFromCubit,
                    routeName: allFutureDaysRouteName,
                    backgroundColorCard: Colors.blue,
                  );
                },
              ),
              const SizedBox(height: 20),
              BlocBuilder<PastDataCubit, List<Holiday>>(
                builder: (context, holidaysFromCubit) {
                  return HolidaysBox(
                    title: 'Past Days Off',
                    data: holidaysFromCubit,
                  routeName: allPastDaysRouteName,
                    backgroundColorCard: Colors.red,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

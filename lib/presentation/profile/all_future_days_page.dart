import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import 'package:east_wolf_calendar_app/app/config/environment.dart';
import 'package:east_wolf_calendar_app/app/routing/app_router.dart';
import 'package:east_wolf_calendar_app/bloc/login_cubit/login_cubit.dart';
import 'package:east_wolf_calendar_app/components.dart/holidays_box_all.dart';
import 'package:east_wolf_calendar_app/bloc/data_cubit/data_cubit.dart';
import 'package:east_wolf_calendar_app/domain/models/holidays.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


class AllFutureDaysPage extends StatefulWidget {
  const AllFutureDaysPage({super.key});

  @override
  State<AllFutureDaysPage> createState() => _AllFutureDaysPageState();
}

class _AllFutureDaysPageState extends State<AllFutureDaysPage> {


Future<List<Holiday>> getUserHolidays(String userId) async {
  try {
     final databases = Databases(client);
   // 3️⃣ List documents for the current user
    final result = await databases.listDocuments(
      databaseId: Environment.databaseId,
      collectionId: Environment.collectionId,
      queries: [
        Query.equal('userId', userId), // only this user's holidays
      ],
    );

    // 4️⃣ Convert Appwrite documents to Holiday objects
    return result.documents.map((doc) {
      return Holiday(
        startDate: DateTime.parse(doc.data['startDate']),
        endDate: DateTime.parse(doc.data['endDate']),
        reason: doc.data['reason'],
         id: doc.$id
      );
    }).toList();
  } catch (e) {
    print('Error fetching holidays: $e');
    return [];
  }
}






  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        "All Holidays",
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    body: Padding(
      padding: const EdgeInsets.all(16.0),
      child: BlocBuilder<LoginCubit, LoginState>(
        builder: (context, loginState) {
          final user = loginState.userData as User?;
          final userId = user?.$id;

          return SingleChildScrollView(
            child: FutureBuilder<List<Holiday>>(
              future: userId != null
                  ? getUserHolidays(userId)
                  : Future.value([]),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}');
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Text('No holidays found.');
                } else {
                  final holidays = snapshot.data!;
                  return AllHolidaysBox(
                    data: holidays,
                    backgroundColorCard: Colors.blue,
                  );
                }
              },
            ),
          );
        },
      ),
    ),
  );
}

}


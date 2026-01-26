import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:east_wolf_calendar_app/components.dart/components.dart';

class AllFutureDaysPage extends StatelessWidget {
  const AllFutureDaysPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
  icon: const Icon(
    Icons.arrow_back_ios_new,
    size: 24,
  ),
  onPressed: () => Navigator.pop(context),
),
        title: const Text(
          "All Future Holidays",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
      ),
      body: Padding(
  padding: const EdgeInsets.symmetric(horizontal: 16),
  child: Align(
    alignment: Alignment.topCenter,
    child: Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 52), 
      child: BlocBuilder<DataCubit, List<Holiday>>(
        builder: (context, holidays) {
          if (holidays.isEmpty) {
            return const Center(
              child: Text(
                "No future holidays found.",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return AllHolidaysBox(isFuture: true);
        },
      ),
    ),
  ),
),

    );
  }
}






// dropdown fix sa selectezi anul ca la iphone
// confirm button itnerface sa se deschisa un bottomsheet modal
// calendarul sa fie full page
// adaugat/editat poza si nume
// button log off nu are contur
// toate butoane 16 pe 16
//poate mutat log off button jos de tot
//buttom sheet modal la edit si [pe unde mai apare peste navigatie
// si la edit holidays sa modific cu scroll din ala iphone, nu sa stai tu sa scrii cu tastatura
// office bottom sheet modal arata bine, inspirat asa si in celelalte locuri
// rezolvat scroll de ora ios sa nu mai aiba buton de cancel si eventual butonul de save sa fie jos si sa fie peste nav bar
// remove back button profile
//refactor days off card si maybe toata pagina\
//capitalized titlu, nu upper case
// schimbare titlu din office schedule la attendecy sau ceva de genul
// salveaza preferintele de tema in memoria telefonului
// adminul sa vad si cine ce vine cand
//adminul sa vada si el un calendar cu highlighturi pt concediile fiecarui user
// manage project reparat
//hudul acela mic sa devina o pagina separata indetaliata si sa se poata deschide si daca apas pe numele userului de pe un holiday card
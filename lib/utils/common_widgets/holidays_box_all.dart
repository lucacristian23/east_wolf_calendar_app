import 'package:east_wolf_calendar_app/components.dart/components.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:flutter/material.dart';

class AllHolidaysBox extends StatefulWidget {
  final List<Holiday> data;
  final Color backgroundColorCard;
  const AllHolidaysBox({
    super.key,
    required this.data,
    required this.backgroundColorCard,
  });

  @override
  State<AllHolidaysBox> createState() => _AllHolidaysBoxState();
}

class _AllHolidaysBoxState extends State<AllHolidaysBox> {
  void deleteHoliday(Holiday holiday) {
    setState(() {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Holiday deleted!')));
      widget.data.removeWhere(
        (h) => h.startDate == holiday.startDate && h.endDate == holiday.endDate,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Holiday cards list (all holidays)
          ...widget.data.map(
            (h) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: HolidayCard(
                holiday: h,
                onDelete: deleteHoliday,
                backgroundColor: widget.backgroundColorCard,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

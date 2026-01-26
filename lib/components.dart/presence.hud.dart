import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';






class PresenceHud extends StatefulWidget {
  final DateTime date;
  final String dateString;
  final bool isDarkMode;
  final ThemeData theme;
  final Color textColor;
  
  // Callbacks for logic
  final Function(TimeOfDay, String) onSubmit;
  final Function(TimeOfDay) onUpdateTime;
  final Function(String) onUpdateNote;
  final VoidCallback onCancel;

  const PresenceHud({
    super.key,
    required this.date,
    required this.dateString,
    required this.isDarkMode,
    required this.theme,
    required this.textColor,
    required this.onSubmit,
    required this.onUpdateTime,
    required this.onUpdateNote,
    required this.onCancel,
  });

  @override
  State<PresenceHud> createState() => _PresenceHudState();
}

class _PresenceHudState extends State<PresenceHud> {
  final TextEditingController _noteController = TextEditingController();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);
  
  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  // Helper for Time Picker
  Future<void> _pickTime(BuildContext context, {bool isUpdate = false}) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isUpdate ? TimeOfDay.now() : _selectedTime,
    );
    
    if (picked != null) {
      if (isUpdate) {
        widget.onUpdateTime(picked);
      } else {
        setState(() {
          _selectedTime = picked;
        });
      }
    }
  }

  // Helper for Note Editor Dialog
  Future<void> _showNoteEditor(BuildContext context, String currentNote) async {
    final controller = TextEditingController(text: currentNote);
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Update Note"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: "e.g., bringing donuts 🍩",
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              widget.onUpdateNote(controller.text);
              Navigator.pop(context);
            },
            child: const Text("Save"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return StreamBuilder<DocumentSnapshot>(
      stream: currentUser != null
          ? FirebaseFirestore.instance
              .collection('office_presence')
              .doc('${currentUser.uid}_${widget.dateString}')
              .snapshots()
          : null,
      builder: (context, userSnapshot) {
        final isGoing = userSnapshot.hasData && userSnapshot.data!.exists;

        // ⭐️ Case A: Already Going (Compacted Layout)
        if (isGoing) {
          final data = userSnapshot.data!.data() as Map<String, dynamic>;
          final myTime = data['arrivalTime'];
          final myNote = data['note'] ?? '';

          return Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16, // Reduced top padding
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            decoration: BoxDecoration(
              color: widget.isDarkMode ? const Color(0xFF2C2C2E) : Colors.grey[100],
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header + Cancel Button in one row to save space
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          "You're going!",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: widget.theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.check_circle_rounded, color: widget.theme.colorScheme.primary, size: 20),
                      ],
                    ),
                    // ⭐️ Compact Cancel button
                    TextButton.icon(
                      onPressed: widget.onCancel,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                        minimumSize: const Size(0, 32), // Constrain height
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.cancel_outlined, size: 16),
                      label: const Text("Cancel", style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ⭐️ Combined Time & Note Row
                Row(
                  children: [
                    // Time Pill
                    Expanded(
                      flex: 4,
                      child: InkWell(
                        onTap: () => _pickTime(context, isUpdate: true),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), // Reduced from 10
                          decoration: BoxDecoration(
                            color: widget.isDarkMode ? Colors.black26 : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: widget.isDarkMode ? Colors.white12 : Colors.grey[300]!),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.access_time_rounded, size: 18, color: widget.textColor),
                              const SizedBox(width: 6),
                              Text(
                                myTime,
                                style: TextStyle(
                                  color: widget.textColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(width: 10),
                    
                    // Note Pill
                    Expanded(
                      flex: 6,
                      child: InkWell(
                        onTap: () => _showNoteEditor(context, myNote),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), // Reduced from 10
                          decoration: BoxDecoration(
                            color: widget.isDarkMode ? Colors.black26 : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: widget.isDarkMode ? Colors.white12 : Colors.grey[300]!),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.edit_note_rounded, size: 18, color: widget.textColor),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  myNote.isEmpty ? "Add note..." : myNote,
                                  style: TextStyle(
                                    color: myNote.isEmpty ? widget.textColor.withOpacity(0.5) : widget.textColor,
                                    fontSize: 14,
                                    fontStyle: myNote.isEmpty ? FontStyle.italic : FontStyle.normal,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }

        // ⭐️ Case B: Not Going -> Show Join UI (Unchanged mostly)
        return Container(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          decoration: BoxDecoration(
            color: widget.isDarkMode ? const Color(0xFF2C2C2E) : Colors.grey[100],
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Going to the office?",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: widget.textColor,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  // Time Picker Button
                  Expanded(
                    flex: 2,
                    child: InkWell(
                      onTap: () => _pickTime(context),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        decoration: BoxDecoration(
                          color: widget.isDarkMode ? Colors.black26 : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: widget.isDarkMode ? Colors.white24 : Colors.grey[300]!,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.access_time_rounded, size: 20, color: widget.textColor),
                            const SizedBox(width: 8),
                            Text(
                              _selectedTime.format(context),
                              style: TextStyle(
                                color: widget.textColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Join Button
                  Expanded(
                    flex: 3,
                    child: ElevatedButton(
                      onPressed: () {
                        widget.onSubmit(_selectedTime, _noteController.text);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.theme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        "I'm Going!",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Note Field
              TextField(
                controller: _noteController,
                decoration: InputDecoration(
                  hintText: "Add a note (e.g., bringing donuts 🍩)",
                  hintStyle: TextStyle(
                    color: widget.isDarkMode ? Colors.white38 : Colors.grey,
                  ),
                  filled: true,
                  fillColor: widget.isDarkMode ? Colors.black26 : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                style: TextStyle(color: widget.textColor),
              ),
            ],
          ),
        );
      },
    );
      }}
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../Model/reminder_model.dart';
import '../Servies/noti_serv.dart';
import 'home_screen.dart';

const List<String> days = [
  'All',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

class AddReminderScreen extends StatefulWidget {
  final Reminder? editReminder;
  final int? index;

  const AddReminderScreen({super.key, this.editReminder, this.index});

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  final List<String> _icons = ['pill.png', 'pill_rounded.png', 'syringe.png', 'inhaler.png'];

  int currentIndex = 0;
  String image = '';
  String title = '';
  String description = '';
  DateTime dateTime = DateTime.now();
  String maintime = '';
  String dropdownValue = days.first;

  @override
  void initState() {
    super.initState();
    if (widget.editReminder != null) {
      final r = widget.editReminder!;
      title = r.title;
      description = r.description;
      image = r.image;
      dateTime = r.dateTime;
      maintime = r.maintime;
      dropdownValue = r.repeatDays;
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(dateTime),
    );
    if (time != null) {
      setState(() {
        maintime = '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
        dateTime = DateTime(
          dateTime.year,
          dateTime.month,
          dateTime.day,
          time.hour,
          time.minute,
        );
      });
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: dateTime,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      setState(() {
        dateTime = DateTime(date.year, date.month, date.day, dateTime.hour, dateTime.minute);
      });
    }
  }

  Future<void> _saveReminder() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final reminder = Reminder(
        title: title,
        description: description,
        dateTime: dateTime,
        image: image,
        repeatDays: dropdownValue,
        maintime: maintime,
      );

      final box = Hive.box<Reminder>('reminders');

      if (widget.editReminder != null && widget.index != null) {
        await NotificationService().cancelAllNotification();
        await box.putAt(widget.index!, reminder);
      } else {
        final key = await box.add(reminder);

        if (reminder.repeatDays == 'All') {
          final hour = int.parse(maintime.split(':')[0]);
          final minute = int.parse(maintime.split(':')[1]);

          await NotificationService().scheduleAlarmNotification(
            id: key,
            title: reminder.title,
            hour: hour,
            minute: minute,
          );
        }
      }

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
              (_) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editReminder != null ? 'Update Reminder' : 'Add Reminder'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildTextInput(
              label: 'Title',
              icon: Icons.title,
              initialValue: title,
              onSaved: (val) => title = val!,
            ),
            _buildTextInput(
              label: 'Description',
              icon: Icons.description,
              initialValue: description,
              onSaved: (val) => description = val!,
            ),
            const SizedBox(height: 10),
            _buildIconsList(),
            const SizedBox(height: 10),
            _buildDateField(),
            const SizedBox(height: 10),
            _buildTimeField(),
            const SizedBox(height: 10),
            _buildDropdown(),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveReminder,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(20),
                backgroundColor: Colors.blue,
              ),
              child: Text(
                widget.editReminder != null ? 'Update' : 'Add',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextInput({
    required String label,
    required IconData icon,
    String? initialValue,
    FormFieldSetter<String>? onSaved,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        initialValue: initialValue,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.all(20),
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
        ),
        validator: (val) => (val == null || val.isEmpty) ? 'Enter $label' : null,
        onSaved: onSaved,
      ),
    );
  }

  Widget _buildIconsList() {
    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _icons.length,
        itemBuilder: (context, index) {
          final iconName = _icons[index];
          final isSelected = currentIndex == index;
          return GestureDetector(
            onTap: () {
              setState(() {
                currentIndex = index;
                image = iconName.split('.')[0];
              });
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected ? Colors.blue.withOpacity(0.2) : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Image.asset('assets/images/$iconName'),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDateField() {
    return TextFormField(
      readOnly: true,
      onTap: _pickDate,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.all(20),
        labelText: 'Select Date',
        prefixIcon: const Icon(Icons.calendar_today),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
      ),
      controller: TextEditingController(
        text: "${dateTime.toLocal()}".split(' ')[0],
      ),
    );
  }

  Widget _buildTimeField() {
    return TextFormField(
      readOnly: true,
      onTap: _pickTime,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.all(20),
        labelText: 'Select Time',
        prefixIcon: const Icon(Icons.access_alarms),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
      ),
      controller: TextEditingController(
        text: "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}",
      ),
    );
  }

  Widget _buildDropdown() {
    return DropdownButtonFormField<String>(
      value: dropdownValue,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.all(20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
      ),
      icon: const Icon(Icons.arrow_drop_down),
      isExpanded: true,
      onChanged: (value) => setState(() => dropdownValue = value!),
      items: days.map((day) {
        return DropdownMenuItem(value: day, child: Text(day));
      }).toList(),
    );
  }
}

// const List<String> days = [
//   'All',
//   'Monday',
//   'Tuesday',
//   'Wednesday',
//   'Thursday',
//   'Friday',
//   'Saturday',
//   'Sunday',
// ];
//
// class AddReminderScreen extends StatefulWidget {
//   final Reminder? editReminder;
//   final int? index;
//
//   const AddReminderScreen({super.key, this.editReminder, this.index});
//
//   @override
//   State<AddReminderScreen> createState() => _AddReminderScreenState();
// }
//
// class _AddReminderScreenState extends State<AddReminderScreen> {
//   int currentIndex = 0;
//   final _formKey = GlobalKey<FormState>();
//   final List<String> _icons = [
//     'pill.png',
//     'pill_rounded.png',
//     'syringe.png',
//     'inhaler.png',
//   ];
//   String image = '';
//   String title = '';
//   String description = '';
//   DateTime dateTime = DateTime.now();
//   String maintime = '';
//
//   // int hour = DateTime.now().hour;
//   // int minute = DateTime.now().minute;
//   String dropdownValue = days.first;
//
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     if (widget.editReminder != null) {
//       title = widget.editReminder!.title;
//       description = widget.editReminder!.description;
//       image = widget.editReminder!.image;
//       dateTime = widget.editReminder!.dateTime;
//       maintime = widget.editReminder!.maintime;
//     }
//   }
//
//   Future<void> _pickTime() async {
//     final time = await showTimePicker(
//       context: context,
//       initialTime: TimeOfDay.fromDateTime(dateTime),
//     );
//     if (time == null) return;
//
//     setState(() {
//       maintime = '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
//       dateTime = DateTime(
//         dateTime.year,
//         dateTime.month,
//         dateTime.day,
//         time.hour,
//         time.minute,
//       );
//     });
//   }
//
//
//   Future<void> _pickDate() async {
//     final date = await showDatePicker(
//       context: context,
//       initialDate: dateTime,
//       firstDate: DateTime.now(),
//       lastDate: DateTime(2100),
//     );
//     if (date == null) return;
//
//     setState(() {
//       dateTime = DateTime(date.year, date.month, date.day);
//     });
//   }
//
//   void _saveReminder() async {
//     if (_formKey.currentState!.validate()) {
//       _formKey.currentState!.save();
//       // var reminder = Reminder(
//       //   title: title,
//       //   description: description,
//       //   dateTime: dateTime,
//       //   image: image,
//       //   repeatDays: dropdownValue,
//       //   maintime: maintime,
//       // );
//       //
//       // final box = Hive.box<Reminder>('reminders');
//       //
//       // if (widget.editReminder != null && widget.index != null) {
//       //   await NotificationService().cancelAllNotification();
//       //   await box.putAt(widget.index!, reminder);
//       // } else {
//       //   final key = await box.add(reminder);
//       //   reminder = key as Reminder;
//       // }
//
//       var reminder = Reminder(
//         title: title,
//         description: description,
//         dateTime: dateTime,
//         image: image,
//         repeatDays: dropdownValue,
//         maintime: maintime,
//       );
//
//       final box = Hive.box<Reminder>('reminders');
//
//       if (widget.editReminder != null && widget.index != null) {
//         await NotificationService().cancelAllNotification();
//         await box.putAt(widget.index!, reminder);
//       } else {
//         final key = await box.add(reminder);
//         reminder = box.get(key)!;
//         if (reminder.repeatDays == 'All') {
//           // await NotiService().scheduleNotification(
//           //   id: key,
//           //   title: reminder.title,
//           //   description: reminder.description,
//           //   hour: int.parse(reminder.maintime.split(':')[0]),
//           //   minute: int.parse(reminder.maintime.split(':')[1].split(')')[0]),
//           // );
//           await NotiService().scheduleAlarmNotification(
//             title: reminder.title,
//             hour: int.parse(reminder.maintime.split(':')[0]),
//             minute: int.parse(reminder.maintime.split(':')[1]),
//           );
//         }
//         // } else {
//         //   await NotificationService().scheduleNotification(
//         //     id: key,
//         //     title: reminder.title,
//         //     description: reminder.description,
//         //     hour: int.parse(reminder.maintime.split(':')[0]),
//         //     minute: int.parse(reminder.maintime.split(':')[1].split(')')[0]),
//         //   );
//         // }
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           widget.editReminder != null ? 'Update Reminder' : 'Add Reminder',
//         ),
//       ),
//       body: Form(
//         key: _formKey,
//         child: Column(
//           children: [
//             const SizedBox(height: 20),
//             Padding(
//               padding: EdgeInsets.only(left: 20, right: 20, top: 10),
//               child: TextFormField(
//                 initialValue: title,
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Please enter your title';
//                   }
//                   return null;
//                 },
//                 decoration: InputDecoration(
//                   contentPadding: EdgeInsets.all(20),
//                   hintText: 'Enter Title',
//                   labelText: 'Title',
//                   prefixIcon: Icon(Icons.title),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                 ),
//                 onSaved: (val) => title = val!,
//               ),
//             ),
//             const SizedBox(height: 10),
//             Padding(
//               padding: EdgeInsets.only(left: 20, right: 20, top: 10),
//               child: TextFormField(
//                 initialValue: description,
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Please enter your description';
//                   }
//                   return null;
//                 },
//                 decoration: InputDecoration(
//                   contentPadding: EdgeInsets.all(20),
//                   hintText: 'Enter Description',
//                   labelText: 'Description',
//                   prefixIcon: Icon(Icons.description),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                 ),
//                 onSaved: (val) => description = val!,
//               ),
//             ),
//             const SizedBox(height: 10),
//             SizedBox(width: 350, child: _buildShapesList()),
//             const SizedBox(height: 10),
//             Padding(
//               padding: const EdgeInsets.only(left: 20, right: 20, top: 10),
//               child: TextFormField(
//                 readOnly: true,
//                 onTap: _pickDate,
//                 decoration: InputDecoration(
//                   contentPadding: EdgeInsets.all(20),
//                   hintText: 'Select Date',
//                   labelText: 'Date',
//                   prefixIcon: Icon(Icons.calendar_today),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                 ),
//                 controller: TextEditingController(
//                   text: "${dateTime.toLocal()}".split(
//                     ' ',
//                   )[0], // Display only the date part
//                 ),
//               ),
//             ),
//             const SizedBox(height: 10),
//             Padding(
//               padding: const EdgeInsets.only(left: 20, right: 20, top: 10),
//               child: TextFormField(
//                 readOnly: true,
//                 onTap: _pickTime,
//                 decoration: InputDecoration(
//                   contentPadding: EdgeInsets.all(20),
//                   hintText: 'Select Time',
//                   labelText: 'Time',
//                   prefixIcon: Icon(Icons.access_alarms),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                 ),
//                 controller: TextEditingController(
//                   text: "${dateTime.toLocal()}"
//                       .split(' ')[1]
//                       .substring(0, 5), // Display only the time part
//                 ),
//               ),
//             ),
//             const SizedBox(height: 10),
//             Padding(
//               padding: const EdgeInsets.only(left: 20, right: 20, top: 10),
//               child: DropdownButton<String>(
//                 value: dropdownValue,
//                 borderRadius: BorderRadius.circular(20),
//                 icon: Icon(Icons.arrow_drop_down_outlined),
//                 isExpanded: true,
//                 elevation: 10,
//                 onChanged: (String? value) {
//                   setState(() {
//                     dropdownValue = value!;
//                   });
//                 },
//                 items: days.map<DropdownMenuItem<String>>((String value) {
//                   return DropdownMenuItem<String>(
//                     value: value,
//                     child: Padding(
//                       padding: const EdgeInsets.only(left: 20, right: 20),
//                       child: Text(value),
//                     ),
//                   );
//                 }).toList(),
//               ),
//             ),
//             const SizedBox(height: 10),
//             SizedBox(
//               width: 330,
//               child: ElevatedButton(
//                 onPressed: () {
//                   if (_formKey.currentState!.validate()) {
//                     _saveReminder();
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(builder: (context) => HomeScreen()),
//                     );
//                   }
//                 },
//                 style: ElevatedButton.styleFrom(
//                   padding: EdgeInsets.all(20),
//                   backgroundColor: Colors.blue,
//                 ),
//                 child: Text(
//                   widget.editReminder != null ? 'Update' : 'Add',
//                   style: TextStyle(color: Colors.white),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildShapesList() {
//     return SizedBox(
//       width: double.infinity,
//       height: 80,
//       child: ListView(
//         scrollDirection: Axis.horizontal,
//         padding: EdgeInsets.symmetric(horizontal: 10),
//         children: _icons
//             .asMap()
//             .entries
//             .map((MapEntry map) => _buildIcons(map.key))
//             .toList(),
//       ),
//     );
//   }
//
//   Widget _buildIcons(int index) {
//     return GestureDetector(
//       onTap: () {
//         setState(() {
//           currentIndex = index;
//           image = _icons[index].split('.')[0]; // Get the name without extension
//           // image = _icons[index]; // Get the name without extension
//         });
//       },
//       child: Row(
//         children: [
//           SizedBox(width: 10),
//           Container(
//             padding: EdgeInsets.all(10),
//             height: 70,
//             width: 70,
//             decoration: BoxDecoration(
//               color: (index == currentIndex)
//                   ? Theme.of(
//                       context,
//                     ).colorScheme.secondary.withValues(alpha: 0.3)
//                   : Colors.transparent,
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: Image.asset('assets/images/${_icons[index]}'),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:intl/intl.dart';
import 'package:reminder/Screens/add_reminder_screen.dart';
import '../Model/reminder_model.dart';
import '../Servies/noti_serv.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Box<Reminder> reminderBox = Hive.box<Reminder>('reminders');

  void deleteReminder(int index) async {
    final reminder = reminderBox.getAt(index);
    if (reminder != null) {
      await NotificationService().cancelAllNotification(); // You can change to cancel only one by ID
      await reminder.delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminders'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: ValueListenableBuilder(
        valueListenable: reminderBox.listenable(),
        builder: (context, Box<Reminder> box, _) {
          if (box.isEmpty) {
            return const Center(child: Text('No reminders yet!'));
          }

          final reminders = box.values.toList()
            ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

          return ListView.builder(
            itemCount: reminders.length,
            itemBuilder: (context, index) {
              final reminder = reminders[index];
              return Card(
                margin: const EdgeInsets.all(10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: Colors.grey.shade200,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Image.asset('assets/images/${reminder.image}.png'),
                    ),
                  ),
                  title: Text(
                    reminder.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (reminder.description.isNotEmpty)
                        Text(reminder.description),
                      Text("Day(s): ${reminder.repeatDays}"),
                      Text(
                        'Time: ${DateFormat('dd/MM/yyyy hh:mm a').format(reminder.dateTime)}',
                      ),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => deleteReminder(index),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddReminderScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});
//
//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }
//
// class _HomeScreenState extends State<HomeScreen> {
//   Box<Reminder> reminderBox = Hive.box<Reminder>('reminders');
//
//   void deleteReminder(int index) async {
//     final reminder = reminderBox.getAt(index);
//     if (reminder != null) {
//       await NotificationService().cancelAllNotification();
//       await reminder.delete();
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text('Reminder'), automaticallyImplyLeading: false),
//       body: ValueListenableBuilder(
//         valueListenable: reminderBox.listenable(),
//         builder: (context, Box<Reminder> box, _) {
//           if (box.isEmpty) {
//             return const Center(child: Text('No reminders yet!'));
//           } else {
//             final reminders = box.values.toList()
//               ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
//             return ListView.builder(
//               shrinkWrap: true,
//               itemCount: reminders.length,
//               itemBuilder: (context, index) {
//                 // final reminder = box.getAt(index);
//                 final reminder = reminders[index];
//                 return Card(
//                   margin: const EdgeInsets.all(8.0),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10.0),
//                   ),
//                   child: ListTile(
//                     leading: Container(
//                       width: 70,
//                       height: 70,
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(15.0),
//                         color: Color(0xff2e2b2b), // Change to your desired color
//                       ),
//                       child: Image.asset(
//                         'assets/images/${reminder.image}.png',
//                       ),
//                     ),
//                     title: Text(reminder.title.toString(),style: TextStyle(fontSize: 24,fontWeight: FontWeight.bold,),),
//                     subtitle: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         reminder.description.isEmpty
//                             ? const Text('No Description')
//                             : Text(reminder.description, style: TextStyle(fontSize: 16),),
//                         Text('Day(s): ${reminder.repeatDays.toString()}',style: TextStyle(fontSize: 16),),
//                         Text('Reminder: ${DateFormat('dd/MM/yyyy').format(reminder.dateTime)} ${DateFormat('hh:mm a').format(reminder.dateTime)}',
//                           style: TextStyle(
//                             fontSize: 16,
//                           ),
//                         ),
//                         // Text(
//                         //   reminder.repeatDays.isEmpty
//                         //       ? 'No Repeat'
//                         //       : 'Repeat: ${reminder.repeatDays.join(', ')}',
//                         // ),
//
//                       ],
//                     ),
//                     trailing: IconButton(
//                       icon: const Icon(Icons.delete),
//                       onPressed: () => deleteReminder(index),
//                     ),
//                   ),
//                 );
//               },
//             );
//           }
//         },
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           // NotiService().showNotification(title: 'hi', description: 'hello');
//           // NotiService().scheduleNotification(id: 0, title: 'vansh', description: 'hi', hour: 19, minute: 40);
//           // NotificationService().allDaysNotification(
//           //   id: 0,
//           //   title: 'vansh',
//           //   description: 'hi',
//           //   hour: 19,
//           //   minute: 00,
//           // );
//           Navigator.push(
//             context,
//             MaterialPageRoute(builder: (context) => AddReminderScreen()),
//           );
//         },
//         child: const Icon(Icons.add),
//       ),
//     );
//   }
// }

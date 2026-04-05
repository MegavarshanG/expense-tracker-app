import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CalendarScreen extends StatefulWidget {
  @override
  _CalendarScreenState createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime selectedDate = DateTime.now();
  late PageController _pageController;
  


  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 1000); // Start in middle
  }

  void _changeDate(DateTime newDate) {
    setState(() {
      selectedDate = newDate;
    });
  }

  void _changeMonthYear() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      _changeDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey[900],
      appBar: AppBar(
        title: Text("Calendar View"),
        backgroundColor: Colors.blueGrey[800],
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Selected Date Display
          GestureDetector(
            onTap: _changeMonthYear,
            child: Column(
              children: [
                Text(
                  DateFormat.yMMMM().format(selectedDate), // Month and Year
                  style: TextStyle(fontSize: 20, color: Colors.white),
                ),
                SizedBox(height: 5),
                Text(
                  DateFormat('EEEE, d MMM').format(selectedDate), // Weekday, Date
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                Container(
                  width: 100,
                  height: 2,
                  color: Colors.white, // Line below date
                  margin: EdgeInsets.symmetric(vertical: 8),
                ),
              ],
            ),
          ),

          // Horizontal Date Scroll
          SizedBox(
            height: 100,
            child: PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.horizontal,
              onPageChanged: (index) {
                _changeDate(DateTime.now().add(Duration(days: index - 1000)));
              },
              itemBuilder: (context, index) {
                DateTime date = DateTime.now().add(Duration(days: index - 1000));
                bool isSelected = date.day == selectedDate.day &&
                    date.month == selectedDate.month &&
                    date.year == selectedDate.year;

                return GestureDetector(
                  onTap: () {
                    _pageController.animateToPage(
                      index,
                      duration: Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                    _changeDate(date);
                  },
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    width: isSelected ? 80 : 60,
                    height: isSelected ? 90 : 70,
                    margin: EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.black : Colors.blueGrey[700],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      "${date.day}",
                      style: TextStyle(
                        fontSize: isSelected ? 24 : 18,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : Colors.white70,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
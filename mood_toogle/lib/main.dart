import 'package:flutter/material.dart'; 
import 'package:provider/provider.dart';
import 'dart:math';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => MoodModel()),
        ChangeNotifierProvider(create: (context) => ThemeModel()),
      ],
      child: MyApp(),
    ),
  );
}

// Challenge 4: Random Mood Generator helper
enum MoodType { happy, sad, excited, random }

// Bonus Challenge: Theme Model
class ThemeModel with ChangeNotifier {
  String _currentTheme = 'default';
  String get currentTheme => _currentTheme;

  void setTheme(String theme) {
    _currentTheme = theme;
    notifyListeners();
  }

  ThemeData getThemeData() {
    switch (_currentTheme) {
      case 'dark':
        return ThemeData.dark().copyWith(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.grey,
            primary: Colors.grey[300]!,
            secondary: Colors.grey[400]!,
          ),
          scaffoldBackgroundColor: Colors.grey[900],
        );
      case 'pastel':
        return ThemeData.light().copyWith(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.pink,
            primary: Colors.pink[300]!,
            secondary: Colors.pink[200]!,
          ),
          scaffoldBackgroundColor: Colors.pink[50],
        );
      default:
        return ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            primary: Colors.blue[600]!,
            secondary: Colors.blue[400]!,
          ),
        );
    }
  }
}

// Enhanced Mood Model with all challenges
class MoodModel with ChangeNotifier {
  // Original properties
  String _currentMoodImage = 'assets/happy.png';
  String _currentMoodText = 'Happy';
  
  // Challenge 1: Color Changer
  Color _backgroundColor = Colors.yellow[100]!;
  
  // Challenge 2: Mood Counter
  Map<String, int> _moodCounts = {
    'Happy': 0,
    'Sad': 0,
    'Excited': 0,
    'Random': 0,
  };
  
  // Challenge 3: Mood History
  List<String> _moodHistory = [];

  // Getters
  String get currentMoodImage => _currentMoodImage;
  String get currentMoodText => _currentMoodText;
  Color get backgroundColor => _backgroundColor;
  Map<String, int> get moodCounts => Map.unmodifiable(_moodCounts);
  List<String> get moodHistory => List.unmodifiable(_moodHistory);

  void setHappy() {
    _updateMood('assets/happy.png', 'Happy', Colors.yellow[100]!);
    _incrementCounter('Happy');
    _addToHistory('Happy');
    notifyListeners();
  }

  void setSad() {
    _updateMood('assets/sad.png', 'Sad', Colors.blue[100]!);
    _incrementCounter('Sad');
    _addToHistory('Sad');
    notifyListeners();
  }

  void setExcited() {
    _updateMood('assets/exited.png', 'Excited', Colors.orange[100]!);
    _incrementCounter('Excited');
    _addToHistory('Excited');
    notifyListeners();
  }

  // Challenge 4: Random Mood Generator
  void setRandomMood() {
    final random = Random();
    final randomIndex = random.nextInt(3);
    
    switch (randomIndex) {
      case 0:
        setHappy();
        break;
      case 1:
        setSad();
        break;
      case 2:
        setExcited();
        break;
    }
    
    _incrementCounter('Random');
    _addToHistory('Random');
  }

  // Helper methods
  void _updateMood(String imagePath, String text, Color bgColor) {
    _currentMoodImage = imagePath;
    _currentMoodText = text;
    _backgroundColor = bgColor;
  }

  // Challenge 2: Increment counter
  void _incrementCounter(String mood) {
    _moodCounts[mood] = (_moodCounts[mood] ?? 0) + 1;
  }

  // Challenge 3: Add to history (maintain only 3 items)
  void _addToHistory(String mood) {
    _moodHistory.insert(0, mood); // Add to beginning
    if (_moodHistory.length > 3) {
      _moodHistory.removeAt(3); // Remove oldest
    }
  }
}

// Main App Widget with Theme Support
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeModel>(
      builder: (context, themeModel, child) {
        return MaterialApp(
          title: 'Mood Toggle Challenge',
          theme: themeModel.getThemeData(),
          home: HomePage(),
        );
      },
    );
  }
}

// Home Page with Background Color
class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<MoodModel>(
      builder: (context, moodModel, child) {
        return Scaffold(
          backgroundColor: moodModel.backgroundColor, // Challenge 1: Dynamic background
          appBar: AppBar(
            title: Text('Mood Toggle Challenge'),
            actions: [
              PopupMenuButton<String>(
                onSelected: (theme) {
                  Provider.of<ThemeModel>(context, listen: false).setTheme(theme);
                },
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'default', child: Text('Default Theme')),
                  PopupMenuItem(value: 'dark', child: Text('Dark Theme')),
                  PopupMenuItem(value: 'pastel', child: Text('Pastel Theme')),
                ],
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Text('How are you feeling?', style: TextStyle(fontSize: 24)),
                  SizedBox(height: 30),
                  MoodDisplay(),
                  SizedBox(height: 30),
                  MoodButtons(),
                  SizedBox(height: 30),
                  MoodCounter(), // Challenge 2
                  SizedBox(height: 30),
                  MoodHistory(), // Challenge 3
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// Enhanced Mood Display
class MoodDisplay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<MoodModel>(
      builder: (context, moodModel, child) {
        return Column(
          children: [
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Image.asset(
                    moodModel.currentMoodImage,
                    width: 120,
                    height: 120,
                    fit: BoxFit.contain,
                  ),
                  SizedBox(height: 10),
                  Text(
                    moodModel.currentMoodText,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

//  Random Button
class MoodButtons extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildMoodButton(
              context,
              'Happy',
              'assets/happy.png',
              () => Provider.of<MoodModel>(context, listen: false).setHappy(),
              Colors.yellow[200]!,
            ),
            _buildMoodButton(
              context,
              'Sad',
              'assets/sad.png',
              () => Provider.of<MoodModel>(context, listen: false).setSad(),
              Colors.blue[200]!,
            ),
            _buildMoodButton(
              context,
              'Excited',
              'assets/exited.png',
              () => Provider.of<MoodModel>(context, listen: false).setExcited(),
              Colors.orange[200]!,
            ),
          ],
        ),
        SizedBox(height: 20),
        // Challenge 4: Random Mood Button
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.purple[300],
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
          onPressed: () {
            Provider.of<MoodModel>(context, listen: false).setRandomMood();
          },
          icon: Text('?', style: TextStyle(fontSize: 20)),
          label: Text('Random Mood', style: TextStyle(fontSize: 16)),
        ),
      ],
    );
  }

  Widget _buildMoodButton(BuildContext context, String label, String imagePath, 
      VoidCallback onPressed, Color color) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.black87,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
      onPressed: onPressed,
      icon: Image.asset(imagePath, width: 20, height: 20),
      label: Text(label),
    );
  }
}

// Challenge 2: Mood Counter Widget
class MoodCounter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<MoodModel>(
      builder: (context, moodModel, child) {
        return Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 5,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                'Mood Counter',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildCounterItem('Happy', moodModel.moodCounts['Happy']!, '😊'),
                  _buildCounterItem('Sad', moodModel.moodCounts['Sad']!, '😢'),
                  _buildCounterItem('Excited', moodModel.moodCounts['Excited']!, '🎉'),
                  _buildCounterItem('Random', moodModel.moodCounts['Random']!, '🤪'),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCounterItem(String label, int count, String emoji) {
    return Column(
      children: [
        Text(emoji, style: TextStyle(fontSize: 24)),
        SizedBox(height: 5),
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }
}

// Challenge 3: Mood History Widget
class MoodHistory extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<MoodModel>(
      builder: (context, moodModel, child) {
        return Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 5,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                'Recent Mood History',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 15),
              moodModel.moodHistory.isEmpty
                  ? Text(
                      'No history yet',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                      ),
                    )
                  : Column(
                      children: moodModel.moodHistory
                          .asMap()
                          .entries
                          .map((entry) => _buildHistoryItem(
                                entry.value,
                                entry.key + 1,
                              ))
                          .toList(),
                    ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHistoryItem(String mood, int position) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 25,
            height: 25,
            decoration: BoxDecoration(
              color: _getPositionColor(position),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                position.toString(),
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          SizedBox(width: 15),
          Text(
            mood,
            style: TextStyle(
              fontSize: 16,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Color _getPositionColor(int position) {
    switch (position) {
      case 1:
        return Color(0xFFFFD700); // gold
      case 2:
        return Colors.grey[400]!;
      case 3:
        return Colors.brown[400]!;
      default:
        return Colors.grey;
    }
  }
}

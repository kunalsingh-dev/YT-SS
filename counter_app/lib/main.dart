import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:volume_controller/volume_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const CounterApp());
}

class CounterApp extends StatelessWidget {
  const CounterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'नाम जप Counter',
      theme: ThemeData(
        primarySwatch: Colors.teal,
      ),
      home: const CounterHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class CounterHomePage extends StatefulWidget {
  const CounterHomePage({super.key});

  @override
  State<CounterHomePage> createState() => _CounterHomePageState();
}

class _CounterHomePageState extends State<CounterHomePage>
    with TickerProviderStateMixin {
  int currentCount = 0;
  int totalCount = 0;
  int circlesCompleted = 0;
  final int countsPerCircle = 108;
  
  late AnimationController _progressController;
  late AnimationController _pulseController;
  late Animation<double> _progressAnimation;
  late Animation<double> _pulseAnimation;
  
  double _previousVolume = 0.0;
  
  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadSavedData();
    _initializeVolumeListener();
  }
  
  void _initializeAnimations() {
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );
    
    _pulseAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.elasticOut),
    );
  }
  
  void _initializeVolumeListener() async {
    VolumeController().listener((volume) {
      if (_previousVolume != 0.0 && volume != _previousVolume) {
        // Volume button pressed
        _incrementCount();
      }
      _previousVolume = volume;
    });
    
    // Get initial volume
    _previousVolume = await VolumeController().getVolume();
  }
  
  void _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      currentCount = prefs.getInt('currentCount') ?? 0;
      totalCount = prefs.getInt('totalCount') ?? 0;
      circlesCompleted = prefs.getInt('circlesCompleted') ?? 0;
    });
    _updateProgress();
  }
  
  void _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('currentCount', currentCount);
    await prefs.setInt('totalCount', totalCount);
    await prefs.setInt('circlesCompleted', circlesCompleted);
  }
  
  void _incrementCount() {
    setState(() {
      currentCount++;
      totalCount++;
    });
    
    // Animation feedback
    _pulseController.forward().then((_) => _pulseController.reverse());
    
    if (currentCount >= countsPerCircle) {
      // Circle completed
      setState(() {
        currentCount = 0;
        circlesCompleted++;
      });
      
      _progressController.reset();
      
      // Show completion dialog
      _showCompletionDialog();
    }
    
    _updateProgress();
    _saveData(); // Save data after each increment
    
    // Haptic feedback
    HapticFeedback.lightImpact();
  }
  
  void _updateProgress() {
    final progress = currentCount / countsPerCircle;
    _progressController.animateTo(progress);
  }
  
  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('🎉 माला पूर्ण!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Circle $circlesCompleted completed!'),
              const SizedBox(height: 10),
              Text('Total count: $totalCount'),
              const SizedBox(height: 10),
              Text('Next target: ${(circlesCompleted + 1) * countsPerCircle}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Continue'),
            ),
          ],
        );
      },
    );
  }
  
  void _resetCount() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Reset Counter'),
          content: const Text('Are you sure you want to reset all counts?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  currentCount = 0;
                  totalCount = 0;
                  circlesCompleted = 0;
                });
                _progressController.reset();
                _saveData(); // Save reset data
                Navigator.of(context).pop();
              },
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: _incrementCount,
        child: Stack(
          children: [
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF4A90A4), // Teal blue like in image
                    Color(0xFF2E7D8A),
                  ],
                ),
              ),
              child: SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: const Column(
                        children: [
                          Text(
                            'राधावल्लभ',
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'श्रीहरिवंश',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Circular Progress Counter
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 40),
                      child: AnimatedBuilder(
                        animation: Listenable.merge([_progressAnimation, _pulseAnimation]),
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _pulseAnimation.value,
                            child: Container(
                              width: 200,
                              height: 200,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.1),
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Background circle
                                  Container(
                                    width: 180,
                                    height: 180,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.3),
                                        width: 8,
                                      ),
                                    ),
                                  ),
                                  // Progress circle
                                  SizedBox(
                                    width: 180,
                                    height: 180,
                                    child: CircularProgressIndicator(
                                      value: _progressAnimation.value,
                                      strokeWidth: 8,
                                      backgroundColor: Colors.transparent,
                                      valueColor: const AlwaysStoppedAnimation<Color>(
                                        Color(0xFF2E7D32),
                                      ),
                                    ),
                                  ),
                                  // Count display
                                  Text(
                                    '$currentCount',
                                    style: const TextStyle(
                                      fontSize: 48,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    
                    // Info section
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Column(
                        children: [
                          Text(
                            "Today's Mala Count: $circlesCompleted",
                            style: const TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Total Count: $totalCount',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Next Target: ${(circlesCompleted + 1) * countsPerCircle}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white60,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 40),
                    
                    // Instructions
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 40),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2E7D32),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.touch_app,
                            color: Colors.white,
                            size: 30,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Tap Anywhere to Count',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Entire screen is tappable • 108 counts per circle',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                              fontStyle: FontStyle.italic,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 30),
                    
                    // Reset button
                    ElevatedButton.icon(
                      onPressed: _resetCount,
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      label: const Text(
                        'Reset Count',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD32F2F),
                        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  @override
  void dispose() {
    _progressController.dispose();
    _pulseController.dispose();
    VolumeController().removeListener();
    super.dispose();
  }
}
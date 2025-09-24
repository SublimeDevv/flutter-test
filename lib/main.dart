import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(const SemaforoApp());
}

class SemaforoApp extends StatelessWidget {
  const SemaforoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Semáforo Animado',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const PantallaSemaforo(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class PantallaSemaforo extends StatefulWidget {
  const PantallaSemaforo({super.key});

  @override
  State<PantallaSemaforo> createState() => _PantallaSemaforoState();
}

class _PantallaSemaforoState extends State<PantallaSemaforo>
    with TickerProviderStateMixin {
  int _colorIndex = 0;
  late AnimationController _carController;
  late Animation<double> _carAnimation;
  late AnimationController _lightController;
  late Animation<double> _lightAnimation;
  Timer? _autoTimer;
  bool _autoMode = false;

  final List<String> _colores = ['rojo', 'amarillo', 'verde'];
  final List<Color> _colorValues = [Colors.red, Colors.yellow, Colors.green];
  final List<Duration> _duraciones = [
    const Duration(seconds: 4), // rojo
    const Duration(seconds: 2), // amarillo
    const Duration(seconds: 3), // verde
  ];

  @override
  void initState() {
    super.initState();
    
    _carController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _carAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _carController,
      curve: Curves.linear,
    ));

    _lightController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _lightAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _lightController,
      curve: Curves.elasticInOut,
    ));

    _updateCarSpeed();
    _lightController.repeat(reverse: true);
  }

  void _updateCarSpeed() {
    _carController.stop();
    
    switch (_colorIndex) {
      case 0: // rojo - parar
        break;
      case 1: // amarillo - lento
        _carController.duration = const Duration(seconds: 4);
        _carController.repeat();
        break;
      case 2: // verde - rápido
        _carController.duration = const Duration(seconds: 1);
        _carController.repeat();
        break;
    }
  }

  void _cambiarColor() {
    setState(() {
      _colorIndex = (_colorIndex + 1) % 3;
    });
    _updateCarSpeed();
  }

  void _toggleAutoMode() {
    setState(() {
      _autoMode = !_autoMode;
    });
    
    if (_autoMode) {
      _startAutoTimer();
    } else {
      _autoTimer?.cancel();
    }
  }

  void _startAutoTimer() {
    _autoTimer?.cancel();
    _autoTimer = Timer(_duraciones[_colorIndex], () {
      if (_autoMode) {
        _cambiarColor();
        _startAutoTimer();
      }
    });
  }

  @override
  void dispose() {
    _carController.dispose();
    _lightController.dispose();
    _autoTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Semáforo Animado'),
        backgroundColor: _colorValues[_colorIndex],
      ),
      body: Column(
        children: [
          // Semáforo
          Expanded(
            flex: 2,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      spreadRadius: 5,
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildLuz(Colors.red, _colorIndex == 0),
                    _buildLuz(Colors.yellow, _colorIndex == 1),
                    _buildLuz(Colors.green, _colorIndex == 2),
                  ],
                ),
              ),
            ),
          ),
          
          Expanded(
            flex: 1,
            child: Container(
              width: double.infinity,
              color: Colors.grey[300],
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: RoadPainter(),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _carAnimation,
                    builder: (context, child) {
                      return Positioned(
                        left: MediaQuery.of(context).size.width * _carAnimation.value - 30,
                        top: 50,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          transform: Matrix4.identity()
                            ..scale(_colorIndex == 2 ? 1.2 : 1.0), 
                          child: const Text(
                            '🚗',
                            style: TextStyle(fontSize: 40),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _toggleAutoMode,
                      icon: Icon(_autoMode ? Icons.pause : Icons.play_arrow),
                      label: Text(_autoMode ? 'Parar Auto' : 'Modo Auto'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _autoMode ? Colors.orange : Colors.blue,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _autoMode ? null : _cambiarColor,
                      icon: const Icon(Icons.traffic),
                      label: const Text('Cambiar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _colorValues[_colorIndex],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Estado: ${_colores[_colorIndex].toUpperCase()}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _colorValues[_colorIndex],
                  ),
                ),
                Text(
                  _getCarStatus(),
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getCarStatus() {
    switch (_colorIndex) {
      case 0:
        return 'Carro: PARADO';
      case 1:
        return 'Carro: LENTO';
      case 2:
        return 'Carro: RÁPIDO';
      default:
        return '';
    }
  }

  Widget _buildLuz(Color color, bool activo) {
    return AnimatedBuilder(
      animation: _lightAnimation,
      builder: (context, child) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(vertical: 8),
          width: 80,
          height: 80,
          transform: activo 
              ? (Matrix4.identity()..scale(_lightAnimation.value))
              : Matrix4.identity(),
          decoration: BoxDecoration(
            color: activo ? color : color.withOpacity(0.2),
            shape: BoxShape.circle,
            border: Border.all(
              color: activo ? Colors.white : Colors.grey, 
              width: 3
            ),
            boxShadow: activo ? [
              BoxShadow(
                color: color.withOpacity(0.6),
                spreadRadius: 5,
                blurRadius: 15,
                offset: const Offset(0, 0),
              ),
            ] : null,
          ),
        );
      },
    );
  }
}

class RoadPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    const dashWidth = 20.0;
    const dashSpace = 15.0;
    double startX = 0;
    
    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, size.height / 2),
        Offset(startX + dashWidth, size.height / 2),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
    
    canvas.drawLine(
      Offset(0, size.height * 0.25),
      Offset(size.width, size.height * 0.25),
      paint,
    );
    
    canvas.drawLine(
      Offset(0, size.height * 0.75),
      Offset(size.width, size.height * 0.75),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
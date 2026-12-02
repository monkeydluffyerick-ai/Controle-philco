
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// Caso o pacote android_tv_remote precise de ajuste de versão, 
// as chamadas de envio de tecla ficam centralizadas na função _sendKey() abaixo.

void main() {
  runApp(const ControlePhilcoApp());
}

class ControlePhilcoApp extends StatelessWidget {
  const ControlePhilcoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Controle Philco TV',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1E1B26),
      ),
      home: const RemoteScreen(),
    );
  }
}

class RemoteScreen extends StatefulWidget {
  const RemoteScreen({super.key});

  @override
  State<RemoteScreen> createState() => _RemoteScreenState();
}

class _RemoteScreenState extends State<RemoteScreen> {
  int _selectedTab = 0;
  String _tvIp = '';
  bool _isConnected = false;

  // Função central para enviar comandos para a Android TV
  void _sendKey(String keyCode) {
    HapticFeedback.lightImpact(); // Vibração suave ao tocar

    if (!_isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Conecte-se à TV primeiro (Comando: $keyCode)'),
          duration: const Duration(milliseconds: 900),
          backgroundColor: const Color(0xFF332F3D),
        ),
      );
      return;
    }

    // Aqui entra o envio via socket/protocolo Android TV Remote (porta 6466)
    debugPrint('Enviando comando para $_tvIp: $keyCode');
  }

  // Janela para digitar o IP da Philco Android TV e parear
  void _showConnectDialog() {
    final ipController = TextEditingController(text: _tvIp);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF282433),
        title: const Text('Conectar Philco Android TV'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Na TV, vá em Configurações > Rede ou Sobre > Status para ver o IP.',
              style: TextStyle(fontSize: 13, color: Colors.white70),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ipController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'IP da TV (ex: 192.168.1.50)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE05244),
            ),
            onPressed: () {
              setState(() {
                _tvIp = ipController.text.trim();
                _isConnected = _tvIp.isNotEmpty;
              });
              Navigator.pop(context);
            },
            child: const Text('Conectar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          _isConnected ? 'Philco TV ($_tvIp)' : 'Desconectado',
          style: const TextStyle(fontSize: 15, color: Colors.white70),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.wifi,
              color: _isConnected ? Colors.greenAccent : Colors.orangeAccent,
            ),
            onPressed: _showConnectDialog,
            tooltip: 'Conectar na TV',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 1. LINHA SUPERIOR: Power, Guide, HDMI, Home
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _topPillButton(
                    icon: Icons.power_settings_new,
                    onTap: () => _sendKey('KEYCODE_POWER'),
                  ),
                  _topPillButton(
                    label: 'GUIDE',
                    onTap: () => _sendKey('KEYCODE_GUIDE'),
                  ),
                  _topPillButton(
                    label: 'HDMI',
                    onTap: () => _sendKey('KEYCODE_TV_INPUT'),
                  ),
                  _topPillButton(
                    icon: Icons.home,
                    onTap: () => _sendKey('KEYCODE_HOME'),
                  ),
                ],
              ),

              // 2. BLOCO CENTRAL: Tools, Info, Direcional com Gradiente, Voltar, Exit
              SizedBox(
                height: 310,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Contorno gradiente ao redor do D-Pad
                    CustomPaint(
                      size: const Size(290, 290),
                      painter: _DpadGradientBorderPainter(),
                    ),

                    // Botão TOOLS (Superior Esquerdo)
                    Positioned(
                      top: 10,
                      left: 6,
                      child: _circleButton(
                        label: 'TOOLS',
                        onTap: () => _sendKey('KEYCODE_SETTINGS'),
                      ),
                    ),

                    // Botão INFO (Superior Direito)
                    Positioned(
                      top: 10,
                      right: 6,
                      child: _circleButton(
                        label: 'INFO',
                        onTap: () => _sendKey('KEYCODE_INFO'),
                      ),
                    ),

                    // Botão VOLTAR (Inferior Esquerdo)
                    Positioned(
                      bottom: 10,
                      left: 6,
                      child: _circleButton(
                        icon: Icons.undo,
                        onTap: () => _sendKey('KEYCODE_BACK'),
                      ),
                    ),

                    // Botão EXIT (Inferior Direito)
                    Positioned(
                      bottom: 10,
                      right: 6,
                      child: _circleButton(
                        label: 'EXIT',
                        onTap: () => _sendKey('KEYCODE_ESCAPE'),
                      ),
                    ),

                    // CIMA
                    Positioned(
                      top: 22,
                      child: _circleButton(
                        icon: Icons.eject,
                        onTap: () => _sendKey('KEYCODE_DPAD_UP'),
                      ),
                    ),

                    // BAIXO
                    Positioned(
                      bottom: 22,
                      child: _circleButton(
                        icon: Icons.arrow_drop_down_circle_outlined,
                        onTap: () => _sendKey('KEYCODE_DPAD_DOWN'),
                      ),
                    ),

                    // ESQUERDA
                    Positioned(
                      left: 22,
                      child: _circleButton(
                        icon: Icons.play_arrow,
                        quarterTurns: 2,
                        onTap: () => _sendKey('KEYCODE_DPAD_LEFT'),
                      ),
                    ),

                    // DIREITA
                    Positioned(
                      right: 22,
                      child: _circleButton(
                        icon: Icons.play_arrow,
                        onTap: () => _sendKey('KEYCODE_DPAD_RIGHT'),
                      ),
                    ),

                    // BOTÃO CENTRAL OK COM GRADIENTE
                    GestureDetector(
                      onTap: () => _sendKey('KEYCODE_DPAD_CENTER'),
                      child: Container(
                        width: 78,
                        height: 78,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: const LinearGradient(
                            begin: Alignment.bottomLeft,
                            end: Alignment.topRight,
                            colors: [
                              Color(0xFFFF7B39),
                              Color(0xFFD93B6A),
                              Color(0xFF4F6DF5),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFD93B6A).withOpacity(0.35),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'OK',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 3. BLOCO INFERIOR: VOL, MENU/MUTE/SOURCE, CH
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Barra de Volume
                  _verticalRocker(
                    label: 'VOL',
                    onPlus: () => _sendKey('KEYCODE_VOLUME_UP'),
                    onMinus: () => _sendKey('KEYCODE_VOLUME_DOWN'),
                  ),

                  // Coluna Central: MENU, MUTE, INPUT
                  Column(
                    children: [
                      _topPillButton(
                        label: 'MENU',
                        width: 90,
                        onTap: () => _sendKey('KEYCODE_MENU'),
                      ),
                      const SizedBox(height: 18),
                      _topPillButton(
                        icon: Icons.volume_off,
                        width: 90,
                        onTap: () => _sendKey('KEYCODE_VOLUME_MUTE'),
                      ),
                      const SizedBox(height: 18),
                      _topPillButton(
                        icon: Icons.input,
                        width: 90,
                        onTap: () => _sendKey('KEYCODE_TV_INPUT'),
                      ),
                    ],
                  ),

                  // Barra de Canal
                  _verticalRocker(
                    label: 'CH',
                    onPlus: () => _sendKey('KEYCODE_CHANNEL_UP'),
                    onMinus: () => _sendKey('KEYCODE_CHANNEL_DOWN'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),

      // 4. BARRA DE NAVEGAÇÃO INFERIOR
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF191620),
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedTab,
        selectedItemColor: const Color(0xFF4F8EF7),
        unselectedItemColor: Colors.white60,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        onTap: (index) {
          setState(() => _selectedTab = index);
          if (index == 3) _showConnectDialog();
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_remote),
            label: 'Remoto',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.apps),
            label: 'Controle',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.cast),
            label: 'Espelhamento',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: 'Configurações',
          ),
        ],
      ),
    );
  }

  Widget _topPillButton({
    String? label,
    IconData? icon,
    double width = 72,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: width,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFF282433),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white24, width: 1),
        ),
        alignment: Alignment.center,
        child: icon != null
            ? Icon(icon, color: Colors.white70, size: 22)
            : Text(
                label ?? '',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
      ),
    );
  }

  Widget _circleButton({
    String? label,
    IconData? icon,
    int quarterTurns = 0,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: const Color(0xFF393545),
          borderRadius: BorderRadius.circular(24),
        ),
        alignment: Alignment.center,
        child: icon != null
            ? RotatedBox(
                quarterTurns: quarterTurns,
                child: Icon(icon, color: Colors.white70, size: 26),
              )
            : Text(
                label ?? '',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
      ),
    );
  }

  Widget _verticalRocker({
    required String label,
    required VoidCallback onPlus,
    required VoidCallback onMinus,
  }) {
    return Container(
      width: 68,
      height: 175,
      decoration: BoxDecoration(
        color: const Color(0xFF393545),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: onPlus,
            icon: const Icon(Icons.add, color: Colors.white70, size: 26),
            padding: const EdgeInsets.only(top: 14),
          ),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          IconButton(
            onPressed: onMinus,
            icon: const Icon(Icons.remove, color: Colors.white70, size: 26),
            padding: const EdgeInsets.only(bottom: 14),
          ),
        ],
      ),
    );
  }
}

// Desenha a linha fina em formato de cruz com gradiente ao redor do D-Pad
class _DpadGradientBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..shader = const LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [
          Color(0xFFFF7B39),
          Color(0xFFD93B6A),
          Color(0xFF4F6DF5),
        ],
      ).createShader(rect);

    final path = Path();
    const double arm = 95;
    const double r = 34;

    path.moveTo(arm, r);
    path.quadraticBezierTo(arm, 0, arm + r, 0);
    path.lineTo(size.width - arm - r, 0);
    path.quadraticBezierTo(size.width - arm, 0, size.width - arm, r);
    path.lineTo(size.width - arm, arm - r);
    path.quadraticBezierTo(size.width - arm, arm, size.width - arm + r, arm);
    path.lineTo(size.width - r, arm);
    path.quadraticBezierTo(size.width, arm, size.width, arm + r);
    path.lineTo(size.width, size.height - arm - r);
    path.quadraticBezierTo(
        size.width, size.height - arm, size.width - r, size.height - arm);
    path.lineTo(size.width - arm + r, size.height - arm);
    path.quadraticBezierTo(size.width - arm, size.height - arm,
        size.width - arm, size.height - arm + r);
    path.lineTo(size.width - arm, size.height - r);
    path.quadraticBezierTo(size.width - arm, size.height,
        size.width - arm - r, size.height);
    path.lineTo(arm + r, size.height);
    path.quadraticBezierTo(arm, size.height, arm, size.height - r);
    path.lineTo(arm, size.height - arm + r);
    path.quadraticBezierTo(
        arm, size.height - arm, arm - r, size.height - arm);
    path.lineTo(r, size.height - arm);
    path.quadraticBezierTo(0, size.height - arm, 0, size.height - arm - r);
    path.lineTo(0, arm + r);
    path.quadraticBezierTo(0, arm, r, arm);
    path.lineTo(arm - r, arm);
    path.quadraticBezierTo(arm, arm, arm, arm - r);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

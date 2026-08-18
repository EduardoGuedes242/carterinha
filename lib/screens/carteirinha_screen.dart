import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/carteirinha.dart';
import '../theme.dart';
import 'config_screen.dart';

class CarteirinhaScreen extends StatefulWidget {
  const CarteirinhaScreen({super.key});

  @override
  State<CarteirinhaScreen> createState() => _CarteirinhaScreenState();
}

class _CarteirinhaScreenState extends State<CarteirinhaScreen> {
  Carteirinha? _carteirinha;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final c = await DatabaseHelper.instance.getCarteirinha();
    if (!mounted) return;
    setState(() {
      _carteirinha = c;
      _loading = false;
    });
  }

  Future<void> _openConfig() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ConfigScreen()),
    );
    _load();
  }

  String _valueOr(String value, String fallback) =>
      value.trim().isEmpty ? fallback : value.trim();

  @override
  Widget build(BuildContext context) {
    final c = _carteirinha;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Carteirinha Digital'),
        actions: [
          IconButton(
            tooltip: 'Editar parâmetros',
            icon: const Icon(Icons.settings),
            onPressed: _openConfig,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: kBrandRed))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _buildCard(c),
            ),
    );
  }

  Widget _buildCard(Carteirinha? c) {
    return Container(
      decoration: BoxDecoration(
        color: kCardGray,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Topo: foto + logo + matrícula
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPhoto(c),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  children: [
                    // Logo MULTIVIX EAD
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'MULTIVIX',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 2),
                            height: 2,
                            width: 90,
                            color: kBrandRed,
                          ),
                          const Text(
                            'EAD',
                            style: TextStyle(
                              color: Color(0xFF444444),
                              fontSize: 13,
                              letterSpacing: 3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Matrícula
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: kBoxGray,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'MATRÍCULA',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _valueOr(c?.matricula ?? '', '0000000'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Nome
          Center(
            child: Text(
              _valueOr(c?.nome ?? '', 'NOME DO ALUNO').toUpperCase(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: kBrandRed,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const _CurvedDivider(),
          const SizedBox(height: 24),
          // Curso
          _InfoBlock(
            label: 'CURSO',
            value: _valueOr(c?.curso ?? '', 'CURSO NÃO INFORMADO').toUpperCase(),
          ),
          const SizedBox(height: 22),
          // Datas
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _InfoBlock(
                  label: 'EXPEDIÇÃO',
                  value: _valueOr(c?.dataExpedicao ?? '', '--/--/----'),
                ),
              ),
              Expanded(
                child: _InfoBlock(
                  label: 'STATUS',
                  value: (c == null) ? 'Inativo' : 'Ativo',
                ),
              ),
              Expanded(
                child: _InfoBlock(
                  label: 'VALIDADE',
                  value: _valueOr(c?.dataValidade ?? '', '--/--/----'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          // Identidade e CPF
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _InfoBlock(
                  label: 'IDENTIDADE',
                  value: _valueOr(c?.identidade ?? '', '-------'),
                ),
              ),
              Expanded(
                flex: 2,
                child: _InfoBlock(
                  label: 'CPF',
                  value: _valueOr(c?.cpf ?? '', '---.---.------'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (c == null)
            Center(
              child: TextButton.icon(
                onPressed: _openConfig,
                icon: const Icon(Icons.settings, color: kBrandRed),
                label: const Text(
                  'Configurar carteirinha',
                  style: TextStyle(color: kBrandRed),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPhoto(Carteirinha? c) {
    final foto = c?.foto;
    return Container(
      width: 120,
      height: 150,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white, width: 3),
      ),
      clipBehavior: Clip.antiAlias,
      child: (foto != null && foto.isNotEmpty)
          ? Image.memory(foto, fit: BoxFit.cover)
          : Container(
              color: const Color(0xFFCFCFCF),
              child: const Icon(Icons.person, size: 64, color: Colors.white),
            ),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  final String label;
  final String value;
  const _InfoBlock({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: kLabelGray,
            fontSize: 12,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: kBrandRed,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

/// Divisória com leve curvatura/brilho, como no cartão de referência.
class _CurvedDivider extends StatelessWidget {
  const _CurvedDivider();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 12,
      width: double.infinity,
      child: CustomPaint(painter: _CurvedDividerPainter()),
    );
  }
}

class _CurvedDividerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0x00FFFFFF), Colors.white, Color(0x00FFFFFF)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, size.height * 0.2)
      ..quadraticBezierTo(
        size.width / 2,
        size.height * 1.1,
        size.width,
        size.height * 0.2,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

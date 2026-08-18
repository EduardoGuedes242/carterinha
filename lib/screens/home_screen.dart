import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/carteirinha.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import 'carteirinha_screen.dart';
import 'config_screen.dart';
import 'login_screen.dart';

/// Ação associada a um item de menu.
enum MenuAction { none, carteirinha, config }

class MenuItemData {
  final IconData icon;
  final String label;
  final MenuAction action;
  const MenuItemData(this.icon, this.label, this.action);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Carteirinha? _carteirinha;

  static const List<MenuItemData> _items = [
    MenuItemData(Icons.edit, 'Notas e Faltas', MenuAction.none),
    MenuItemData(Icons.attach_money, 'Financeiro', MenuAction.none),
    MenuItemData(Icons.calendar_month, 'Calendário', MenuAction.none),
    MenuItemData(Icons.print, 'Documentos\nDigitais', MenuAction.none),
    MenuItemData(Icons.swap_horiz, 'Solicitações', MenuAction.none),
    MenuItemData(Icons.badge, 'Carteirinha\nDigital', MenuAction.carteirinha),
    MenuItemData(Icons.school, 'Histórico', MenuAction.none),
    MenuItemData(Icons.folder_open, 'Documentos\nInstitucionais', MenuAction.none),
    MenuItemData(Icons.menu_book, 'Avaliação\nInstitucional', MenuAction.none),
    MenuItemData(Icons.live_tv, 'Aulives', MenuAction.none),
    MenuItemData(Icons.link, 'Links Úteis', MenuAction.config),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final c = await DatabaseHelper.instance.getCarteirinha();
    if (!mounted) return;
    setState(() => _carteirinha = c);
  }

  void _handleTap(MenuAction action) async {
    switch (action) {
      case MenuAction.carteirinha:
        await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CarteirinhaScreen()),
        );
        _load();
        break;
      case MenuAction.config:
        await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ConfigScreen()),
        );
        _load();
        break;
      case MenuAction.none:
        // Item de menu ilustrativo: nenhuma ação.
        break;
    }
  }

  Future<void> _logout() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  String get _nome {
    final n = _carteirinha?.nome ?? '';
    return n.trim().isEmpty ? 'Eduardo Guedes' : n.trim();
  }

  String get _curso {
    final c = _carteirinha?.curso ?? '';
    return c.trim().isEmpty ? 'Análise e Desenvolvimento de Sistemas' : c.trim();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(),
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'MULTIVIX',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
            Container(height: 2, width: 118, color: Colors.white),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.headset_mic_outlined),
            onPressed: () {},
          ),
          _NotificationBell(count: 2, onPressed: () {}),
          const SizedBox(width: 6),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGreeting(),
            const SizedBox(height: 14),
            _buildContextCard(),
            const SizedBox(height: 18),
            _buildMenuGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildGreeting() {
    return Row(
      children: [
        Container(width: 4, height: 22, color: kBrandRed),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Olá, $_nome.',
            style: const TextStyle(
              color: kBrandRed,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContextCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: kCardGray,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Contexto Educacional',
            style: TextStyle(
              color: Color(0xFF555555),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '2024/2 | $_curso | A Distância | EAD',
                        style: const TextStyle(
                          color: kBrandRed,
                          fontSize: 14,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Situação: Cursando',
                        style: TextStyle(color: kBrandRed, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.swap_vert, color: kBrandRed, size: 28),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.92,
      ),
      itemBuilder: (context, index) {
        final item = _items[index];
        final highlighted = item.action == MenuAction.carteirinha;
        return _MenuCard(
          item: item,
          highlighted: highlighted,
          onTap: () => _handleTap(item.action),
        );
      },
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: kBrandRed,
              padding: const EdgeInsets.fromLTRB(18, 26, 18, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, color: kBrandRed, size: 32),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _nome,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'Portal do Aluno',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _drawerItem(Icons.badge, 'Carteirinha Digital', () {
                    Navigator.pop(context);
                    _handleTap(MenuAction.carteirinha);
                  }),
                  _drawerItem(Icons.settings, 'Parâmetros da Carteirinha', () {
                    Navigator.pop(context);
                    _handleTap(MenuAction.config);
                  }),
                  const Divider(),
                  _drawerItem(Icons.edit, 'Notas e Faltas', null),
                  _drawerItem(Icons.attach_money, 'Financeiro', null),
                  _drawerItem(Icons.calendar_month, 'Calendário', null),
                  _drawerItem(Icons.school, 'Histórico', null),
                ],
              ),
            ),
            const Divider(height: 1),
            _drawerItem(Icons.logout, 'Sair', () {
              Navigator.pop(context);
              _logout();
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(IconData icon, String label, VoidCallback? onTap) {
    return ListTile(
      leading: Icon(icon, color: onTap == null ? kLabelGray : kBrandRed),
      title: Text(
        label,
        style: TextStyle(color: onTap == null ? kLabelGray : Colors.black87),
      ),
      onTap: onTap,
    );
  }
}

class _MenuCard extends StatelessWidget {
  final MenuItemData item;
  final bool highlighted;
  final VoidCallback onTap;

  const _MenuCard({
    required this.item,
    required this.highlighted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      elevation: 1.5,
      shadowColor: Colors.black26,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(item.icon, color: kBrandRed, size: 34),
                  const SizedBox(height: 10),
                  Text(
                    item.label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF444444),
                      fontSize: 13,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),
            if (highlighted)
              const Positioned(
                top: 6,
                right: 8,
                child: Icon(Icons.bookmark, color: kBrandRed, size: 20),
              ),
          ],
        ),
      ),
    );
  }
}

class _NotificationBell extends StatelessWidget {
  final int count;
  final VoidCallback onPressed;

  const _NotificationBell({required this.count, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_none),
          onPressed: onPressed,
        ),
        if (count > 0)
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              child: Text(
                '$count',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: kBrandRed,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  Color _iconColor(BuildContext context, String route) {
    final location = GoRouterState.of(context).matchedLocation;
    return location == route
        ? const Color(0xFF3A8F87)
        : Colors.grey;
  }

  void _showAddMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          margin: const EdgeInsets.only(bottom: 80, left: 16, right: 16),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 12,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Add Expense'),
                onTap: () {
                  Navigator.pop(context);
                  context.go('/add-expense');
                },
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('Add Income'),
                onTap: () {
                  Navigator.pop(context);
                  context.go('/add-income');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF3A8F87),
        onPressed: () => _showAddMenu(context),
        child: const Icon(Icons.add),
      ),

      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                icon: Icon(
                  Icons.home,
                  color: _iconColor(context, '/'),
                ),
                onPressed: () => context.go('/'),
              ),
              IconButton(
                icon: Icon(
                  Icons.bar_chart,
                  color: _iconColor(context, '/graph'),
                ),
                onPressed: () => context.go('/graph'),
              ),
              const SizedBox(width: 48),
              IconButton(
                icon: Icon(
                  Icons.credit_card,
                  color: _iconColor(context, '/cards'),
                ),
                onPressed: () => context.go('/cards'),
              ),
              IconButton(
                icon: Icon(
                  Icons.person,
                  color: _iconColor(context, '/profile'),
                ),
                onPressed: () => context.go('/profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

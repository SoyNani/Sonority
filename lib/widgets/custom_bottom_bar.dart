
import 'package:flutter/material.dart';

class CustomBottomBar extends StatefulWidget{
  final int selectedIndex;
  final Function(int) onTap;

  const CustomBottomBar({
    Key? key,
    required this.selectedIndex,
    required this.onTap,
  }) : super(key: key);

  @override
  State<CustomBottomBar> createState() => _CustomBottomBarState();
}

class _CustomBottomBarState extends State<CustomBottomBar>
  with SingleTickerProviderStateMixin {
    late AnimationController _controller;
    late Animation<double> _animation;

    @override
    void initState(){
      super.initState();
      _controller = AnimationController(
        duration: const Duration(milliseconds: 400),
        vsync: this,
      );
      _animation = CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      );
      _controller.forward();
    }

    @override
    void didUpdateWidget(CustomBottomBar oldWidget){
      super.didUpdateWidget(oldWidget);
      if(widget.selectedIndex != oldWidget.selectedIndex){
        _controller.reset();
        _controller.forward();
      } 
    }

    @override
    void dispose(){
      _controller.dispose();
      super.dispose();         
    }

    @override
    Widget build(BuildContext context){
      final colorScheme = Theme.of(context).colorScheme;

      return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.transparent,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Fondo con curva
          Positioned.fill(
            child: CustomPaint(
              painter: _BottomBarPainter(
                color: Colors.white,
                selectedIndex: widget.selectedIndex,
                animation: _animation,
              ),
            ),
          ),
          // Ítems de navegación
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _NavItem(
                icon: Icons.home,
                label: 'Home',
                isSelected: widget.selectedIndex == 0,
                onTap: () => widget.onTap(0),
                animation: _animation,
                index: 0,
              ),
              _NavItem(
                icon: Icons.favorite,
                label: 'Favorites',
                isSelected: widget.selectedIndex == 1,
                onTap: () => widget.onTap(1),
                animation: _animation,
                index: 1,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
  
class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Animation<double> animation;
  final int index;

  const _NavItem({
    Key? key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.animation,
    required this.index,
  });

  @override
  Widget build(BuildContext context){
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          // Movimiento lateral según el índice
          final double offset = isSelected
              ? (index == 0 ? -20.0 : 20.0) * (1 - animation.value)
              : 0.0;

          return Transform.translate(
            offset: Offset(offset, 0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? colorScheme.primary.withOpacity(0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(50),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Icon(
                      icon,
                      key: ValueKey(isSelected),
                      color: isSelected ? colorScheme.primary : Colors.grey,
                      size: isSelected ? 32 : 28,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? colorScheme.primary : Colors.grey,
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BottomBarPainter extends CustomPainter {
  final Color color;
  final int selectedIndex;
  final Animation<double> animation;

  _BottomBarPainter({
    required this.color,
    required this.selectedIndex,
    required this.animation,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final double bubbleX = selectedIndex == 0
        ? size.width * 0.25
        : size.width * 0.75;

    final path = Path();
    path.moveTo(0, 0);

    // Curva decorativa (burbuja)
    path.quadraticBezierTo(
      size.width * 0.5,
      -25,
      size.width,
      0,
    );


    path.lineTo(size.width, 80);
    path.lineTo(0, 80);
    path.close();

    canvas.drawPath(path, paint);

    // Círculo decorativo (burbuja)
    final bubblePaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(bubbleX, 40 * animation.value) - Offset(24, 0),
      30 * animation.value,
      bubblePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _BottomBarPainter oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.animation.value != animation.value;
  }
}

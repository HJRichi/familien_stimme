import 'package:flutter/material.dart';

class UmschaltButton extends StatelessWidget {
  final bool isFavoritenAnsicht;
  final VoidCallback onPressed;

  const UmschaltButton({
    super.key,
    required this.isFavoritenAnsicht,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isFavoritenAnsicht ? Icons.people : Icons.favorite),
          const SizedBox(width: 8),
          Text(
            isFavoritenAnsicht 
                ? 'Zu Alle Kontakte wechseln' 
                : 'Zu Favoriten wechseln',
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }
}
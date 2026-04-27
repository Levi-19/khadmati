import 'package:flutter/material.dart';

class ProvWorkActionsSection extends StatelessWidget {
  final Color turquoiseColor;

  const ProvWorkActionsSection({super.key, required this.turquoiseColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/prov_upload_work'),
            icon: const Icon(Icons.upload_file),
            label: const Text('رفع عمل جديد', style: TextStyle(fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: turquoiseColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 4,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/prov_upload_work'),
            icon: Icon(Icons.photo_library_outlined, color: turquoiseColor),
            label: Text('معرض الأعمال', style: TextStyle(fontWeight: FontWeight.bold, color: turquoiseColor)),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: turquoiseColor, width: 1.8),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
      ],
    );
  }
}

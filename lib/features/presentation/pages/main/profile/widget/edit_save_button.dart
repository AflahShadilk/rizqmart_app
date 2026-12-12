import 'package:flutter/material.dart';

// ---------------- Edit Save Button ----------------

class EditSaveButton extends StatelessWidget {
  final VoidCallback? onSave;

  const EditSaveButton({
    super.key,
    required this.onSave,
  });

  // ---------------- Build Method ----------------

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onSave,
          style: ElevatedButton.styleFrom(minimumSize: const Size(0, 52)),
          child: const Text('Save Changes'),
        ),
      );
}

import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class PickedMealPhoto {
  const PickedMealPhoto({required this.bytes, required this.fileName});

  final Uint8List bytes;
  final String fileName;
}

abstract class MealPhotoPicker {
  Future<PickedMealPhoto?> pick(ImageSource source);
}

class DeviceMealPhotoPicker implements MealPhotoPicker {
  DeviceMealPhotoPicker([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<PickedMealPhoto?> pick(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return PickedMealPhoto(bytes: bytes, fileName: file.name);
  }
}

final mealPhotoPickerProvider = Provider<MealPhotoPicker>((ref) {
  return DeviceMealPhotoPicker();
});

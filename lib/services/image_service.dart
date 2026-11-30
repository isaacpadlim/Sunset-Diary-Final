import 'package:image_picker/image_picker.dart';

enum ImageOrigin { camera, gallery }

abstract class ImageService {
  Future<String?> selectImage(ImageOrigin origin);
}

class DeviceImageService implements ImageService {
  final ImagePicker _picker = ImagePicker();

  @override
  Future<String?> selectImage(ImageOrigin origin) async {
    final image = await _picker.pickImage(
      source: origin == ImageOrigin.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
    );

    return image?.path;
  }
}

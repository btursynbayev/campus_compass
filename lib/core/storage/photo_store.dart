import 'dart:io';

import 'package:path_provider/path_provider.dart';

class PhotoStore {
  Future<String> keepInDocuments(String sourcePath) async {
    final directory = await getApplicationDocumentsDirectory();
    final target = File('${directory.path}/profile_photo.jpg');
    await File(sourcePath).copy(target.path);
    return target.path;
  }
}

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:vector_graphics/vector_graphics.dart';

class CourseArt extends AssetBytesLoader {
  const CourseArt(String fileName)
    : super('assets/figma_vectors/$fileName.vec');

  @override
  Future<ByteData> loadBytes(BuildContext? context) {
    final bundle = context == null
        ? rootBundle
        : DefaultAssetBundle.of(context);
    return bundle.loadStructuredBinaryData(assetName, (bytes) => bytes);
  }
}

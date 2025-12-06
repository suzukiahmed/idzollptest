import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

class BuildSvgPicture extends StatefulWidget {
  const BuildSvgPicture(
      {super.key, required this.assetPath, required this.placeholder});
  final String assetPath;
  final Widget placeholder;

  @override
  State<BuildSvgPicture> createState() => _BuildSvgPictureState();
}

class _BuildSvgPictureState extends State<BuildSvgPicture> {
  Future<bool> assetExists(String assetPath) async {
    try {
      await DefaultAssetBundle.of(context).load(assetPath);
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: assetExists(widget.assetPath),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          if (snapshot.data == true) {
            return SvgPicture.asset(
              widget.assetPath,
              width: 100,
              height: 100,
            );
          } else {
            return widget.placeholder;
          }
        } else {
          return const SizedBox();
        }
      },
    );
  }
}

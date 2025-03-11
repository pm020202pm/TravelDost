import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:shimmer/shimmer.dart';
import 'package:travel_dost/constants.dart';

Widget customText(String text, double fontSize, FontWeight fontWeight, Color color, double? height) {
  return Text(text,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        fontFamily: 'GlacialIndifference',
        height: height ?? 1,
      ),
      overflow: TextOverflow.ellipsis);
}
Widget emptyLottieAnimation(BuildContext context, double height,String s1,String s2){
  Size size = MediaQuery.of(context).size;
  return Center(
      child: Container(
        height: size.height-height,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // SizedBox(height: 130,),
            Lottie.asset('assets/whale.json', height: 200),
            Text(s1, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
            Text(s2, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          ],
        ),
      )
  );
}

Widget gap(double height, double width) {
  return SizedBox(height: height, width: width);
}

Widget mediaIcons(IconData icon, Color iconColor, double iconSize, String url) {
  return Container(
    alignment: Alignment.center,
    width: 40,
    height: 40,
    padding: const EdgeInsets.all(5),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(30),
    ),
    child: InkWell(
        onTap: () {
          // launchUrl(
          //     Uri.parse(url),
          //     mode: LaunchMode.externalApplication);
        },
        child: Icon(
          icon,
          color: iconColor,
          size: iconSize,
        )),
  );
}

class OctagonClipper extends CustomClipper<Path> {
  final double padding;
  OctagonClipper({required this.padding});
  @override
  Path getClip(Size size) {
    final Path path = Path();
    final double width = size.width;
    final double height = size.height;

    // const double padding = 20; // Adjust this value to modify the octagon cut

    path.moveTo(0, 0); // Top-left cut
    path.lineTo(width - padding, 0); // Top-right cut
    path.lineTo(width, padding); // Right-top cut
    path.lineTo(width, height); // Right-bottom cut
    path.lineTo(padding, height); // Bottom-left cut
    path.lineTo(0, height - padding); // Left-bottom cut
    path.close(); // Close the path

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class OctagonalButton extends StatelessWidget {
  const OctagonalButton({super.key, required this.text, required this.padding, required this.textSize, required this.bgColor, required this.borderColor, required this.onTap});
  final String text;
  final double padding;
  final double textSize;
  final Color bgColor;
  final Color borderColor;
  final Function() onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [

          ClipPath(
            clipper: OctagonClipper(padding: 10),
            child: Container(
                padding: EdgeInsets.all(padding),
                decoration: BoxDecoration(
                  // borderRadius: BorderRadius.circular(40),
                  color: bgColor,
                ),
                child: customText(text, textSize, FontWeight.w500, Colors.transparent, 1)
            ),
          ),
          ClipPath(
            clipper: OctagonClipper(padding: 15),
            child: Container(
                padding: EdgeInsets.all(padding-5),
                decoration: BoxDecoration(
                  border: Border.all(color: borderColor, width: 1),
                ),
                child: customText(text, textSize, FontWeight.w500, Colors.white, 1)
            ),
          ),
        ],
      ),
    );
  }
}

class OctagonalIconButton extends StatelessWidget {
  const OctagonalIconButton({super.key, required this.onTap, required this.icon, required this.iconColor, required this.bgColor});
  final Function() onTap;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          border: Border.all(width: 1, color: bgColor),
          borderRadius: BorderRadius.circular(10),
          color: bgColor.withOpacity(0.1),
          // color: bgColor,
        ),
        child: Icon(icon, color: iconColor,),

      ),
    );
  }
}


class ShimmerNetworkImage extends StatelessWidget {
  final String imageUrl;
  final double width;
  final double height;
  final double radius;

  const ShimmerNetworkImage({
    Key? key,
    required this.imageUrl,
    required this.width,
    required this.height,
    required this.radius,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        width: width,
        height: height,
        fit: BoxFit.cover,
        placeholder: (context, url) => Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            width: width,
            height: height,
            color: Colors.white,
          ),
        ),
        errorWidget: (context, url, error) => Image.network(defaultImageUrl),
      ),
    );
  }
}


import 'package:flutter/material.dart';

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


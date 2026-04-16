// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
//
//
// import 'dart:io';
// import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_item.dart';
//
// class InstaTextEditor extends StatefulWidget {
//   final String image;
//
//   const InstaTextEditor({super.key, required this.image});
//
//   @override
//   State<InstaTextEditor> createState() => _InstaTextEditorState();
// }
//
// class _InstaTextEditorState extends State<InstaTextEditor> {
//   final TextEditingController _controller = TextEditingController();
//
//   Color textColor = Colors.white;
//   Color bgColor = Colors.transparent;
//   TextAlign align = TextAlign.center;
//   double fontSize = 28;
//
//   int selectedFont = 0;
//
//   final fonts = [
//     GoogleFonts.poppins,
//     GoogleFonts.oswald,
//     GoogleFonts.lobster,
//     GoogleFonts.montserrat,
//   ];
//
//   /// ✅ IMAGE BUILDER (FIXED)
//   Widget _buildImage() {
//     debugPrint("🔥 IMAGE PATH: ${widget.image}");
//
//     if (widget.image.isEmpty) {
//       debugPrint("❌ IMAGE EMPTY");
//       return const Center(child: Text("No Image", style: TextStyle(color: Colors.white)));
//     }
//
//     /// NETWORK IMAGE
//     if (widget.image.startsWith("http")) {
//       debugPrint("🌐 NETWORK IMAGE");
//
//       return Image.network(
//         widget.image,
//         fit: BoxFit.cover,
//         errorBuilder: (c, e, s) {
//           debugPrint("❌ NETWORK ERROR: $e");
//           return const Center(child: Text("Image Load Error", style: TextStyle(color: Colors.white)));
//         },
//       );
//     }
//
//     /// FILE IMAGE
//     final file = File(widget.image);
//
//     if (!file.existsSync()) {
//       debugPrint("❌ FILE NOT FOUND");
//       return const Center(child: Text("File Not Found", style: TextStyle(color: Colors.white)));
//     }
//
//     debugPrint("📁 FILE IMAGE OK");
//
//     return Image.file(
//       file,
//       fit: BoxFit.cover,
//       errorBuilder: (c, e, s) {
//         debugPrint("❌ FILE ERROR: $e");
//         return const Center(child: Text("Image Error", style: TextStyle(color: Colors.white)));
//       },
//     );
//   }
//
//   // void _save() {
//   //   debugPrint("✅ TEXT SAVED: ${_controller.text}");
//   //   Navigator.pop(context, _controller.text);
//   // }
//   void _save() {
//     final text = _controller.text.trim();
//
//     if (text.isEmpty) {
//       Navigator.pop(context);
//       return;
//     }
//
//     final item = SocialTextOverlayItem(
//       id: DateTime.now().millisecondsSinceEpoch.toString(),
//       text: text,
//       position: const Offset(100, 200),
//       color: textColor,
//       alignment: align,
//       hasBackground: bgColor != Colors.transparent,
//       fontSize: fontSize,
//       backgroundColor:
//       bgColor == Colors.transparent ? null : bgColor,
//     );
//
//     debugPrint("✅ RETURN ITEM: $item");
//
//     Navigator.pop(context, item); // ✅ FIX
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     debugPrint("🔥 BUILD EDITOR");
//
//     return Scaffold(
//       backgroundColor: Colors.black,
//       resizeToAvoidBottomInset: true,
//       body: Stack(
//         children: [
//           /// ✅ BACKGROUND IMAGE
//           Positioned.fill(
//             child: _buildImage(),
//           ),
//
//           /// DARK OVERLAY
//           Positioned.fill(
//             child: Container(color: Colors.black.withOpacity(0.4)),
//           ),
//
//           /// TEXT FIELD
//           Center(
//             child: TextField(
//               controller: _controller,
//               textAlign: align,
//               maxLines: null,
//               autofocus: true,
//               style: fonts[selectedFont](
//                 color: textColor,
//                 fontSize: fontSize,
//                 backgroundColor: bgColor,
//                 fontWeight: FontWeight.w600,
//               ),
//               decoration: const InputDecoration(
//                 hintText: "Type something...",
//                 border: InputBorder.none,
//                 hintStyle: TextStyle(color: Colors.white54),
//               ),
//             ),
//           ),
//
//           /// TOP BAR
//           SafeArea(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 12),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   IconButton(
//                     onPressed: () => Navigator.pop(context),
//                     icon: const Icon(Icons.close, color: Colors.white),
//                   ),
//                   const Text("Text", style: TextStyle(color: Colors.white)),
//                   IconButton(
//                     onPressed: _save,
//                     icon: const Icon(Icons.check, color: Colors.white),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//
//           /// FONT SELECTOR
//           Positioned(
//             top: 70,
//             left: 0,
//             right: 0,
//             child: SizedBox(
//               height: 50,
//               child: ListView.builder(
//                 scrollDirection: Axis.horizontal,
//                 itemCount: fonts.length,
//                 itemBuilder: (context, i) {
//                   return GestureDetector(
//                     onTap: () {
//                       setState(() => selectedFont = i);
//                     },
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 16),
//                       margin: const EdgeInsets.symmetric(horizontal: 6),
//                       decoration: BoxDecoration(
//                         color: selectedFont == i
//                             ? Colors.white
//                             : Colors.white24,
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Center(
//                         child: Text(
//                           "Aa",
//                           style: fonts[i](
//                             color: selectedFont == i
//                                 ? Colors.black
//                                 : Colors.white,
//                           ),
//                         ),
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ),
//
//           /// TOOLBAR
//           Positioned(
//             bottom: 120,
//             left: 20,
//             right: 20,
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12),
//               height: 50,
//               decoration: BoxDecoration(
//                 color: Colors.black54,
//                 borderRadius: BorderRadius.circular(30),
//               ),
//               child: Row(
//                 children: [
//                   /// COLOR
//                   GestureDetector(
//                     onTap: () {
//                       setState(() {
//                         textColor =
//                         textColor == Colors.white ? Colors.red : Colors.white;
//                       });
//                     },
//                     child: const CircleAvatar(
//                       radius: 12,
//                       backgroundColor: Colors.red,
//                     ),
//                   ),
//
//                   const SizedBox(width: 20),
//
//                   /// ALIGN
//                   IconButton(
//                     icon: const Icon(Icons.format_align_center,
//                         color: Colors.white),
//                     onPressed: () {
//                       setState(() {
//                         if (align == TextAlign.center) {
//                           align = TextAlign.left;
//                         } else if (align == TextAlign.left) {
//                           align = TextAlign.right;
//                         } else {
//                           align = TextAlign.center;
//                         }
//                       });
//                     },
//                   ),
//
//                   const Spacer(),
//
//                   /// BG
//                   IconButton(
//                     icon: const Icon(Icons.text_fields,
//                         color: Colors.white),
//                     onPressed: () {
//                       setState(() {
//                         bgColor = bgColor == Colors.transparent
//                             ? Colors.black
//                             : Colors.transparent;
//                       });
//                     },
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_item.dart';

class InstaTextEditor extends StatefulWidget {
  final String image;

  const InstaTextEditor({super.key, required this.image});

  @override
  State<InstaTextEditor> createState() => _InstaTextEditorState();
}

class _InstaTextEditorState extends State<InstaTextEditor> {
  final TextEditingController _controller = TextEditingController();

  double fontSize = 30;
  Color textColor = Colors.white;
  Color bgColor = Colors.transparent;
  TextAlign align = TextAlign.center;

  int selectedStyle = 0;

  final List<FontWeight> fontWeights = [
    FontWeight.w400,
    FontWeight.w600,
    FontWeight.w800,
  ];

  final colors = [
    Colors.white,
    Colors.black,
    Colors.red,
    Colors.yellow,
    Colors.blue,
    Colors.green,
    Colors.purple,
  ];

  Widget _buildImage() {
    return Image.file(
      File(widget.image),
      fit: BoxFit.cover,
    );
  }

  void _save() {
    final text = _controller.text.trim();

    if (text.isEmpty) {
      Navigator.pop(context);
      return;
    }

    final item = SocialTextOverlayItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      position: const Offset(100, 200),
      color: textColor,
      alignment: align,
      hasBackground: bgColor != Colors.transparent,
      fontSize: fontSize,
      backgroundColor:
      bgColor == Colors.transparent ? null : bgColor,
      fontWeight: fontWeights[selectedStyle],
    );

    Navigator.pop(context, item);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          /// IMAGE
          Positioned.fill(child: _buildImage()),

          /// DARK OVERLAY
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.3)),
          ),

          /// LEFT SLIDER (SIZE CONTROL 🔥)
          Positioned(
            left: 10,
            top: 120,
            bottom: 150,
            child: RotatedBox(
              quarterTurns: -1,
              child: Slider(
                value: fontSize,
                min: 16,
                max: 80,
                activeColor: Colors.white,
                inactiveColor: Colors.white24,
                onChanged: (v) {
                  setState(() {
                    fontSize = v;
                  });
                },
              ),
            ),
          ),

          /// TEXT CENTER (NO BOX STYLE)
          Center(
            child: IntrinsicWidth(
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                color: bgColor,
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  maxLines: null,
                  textAlign: align,
                  style: GoogleFonts.poppins(
                    color: textColor,
                    fontSize: fontSize,
                    fontWeight: fontWeights[selectedStyle],
                  ),
                  decoration: const InputDecoration(
                    hintText: "Type something...",
                    border: InputBorder.none,
                    hintStyle: TextStyle(color: Colors.white54),
                  ),
                  cursorColor: textColor,
                ),
              ),
            ),
          ),

          /// TOP BAR
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                  const Text("Text",
                      style: TextStyle(color: Colors.white)),
                  IconButton(
                    onPressed: _save,
                    icon: const Icon(Icons.check, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),

          /// STYLE ROW (Aa Aa Aa 🔥)
          Positioned(
            top: 70,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: fontWeights.length,
                itemBuilder: (_, i) {
                  return GestureDetector(
                    onTap: () => setState(() => selectedStyle = i),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: selectedStyle == i
                            ? Colors.white
                            : Colors.white24,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          "Aa",
                          style: GoogleFonts.poppins(
                            color: selectedStyle == i
                                ? Colors.black
                                : Colors.white,
                            fontWeight: fontWeights[i],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          /// TOOLBAR (COLOR + ALIGN + BG)
          Positioned(
            bottom: 120,
            left: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              height: 50,
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  /// COLOR PICKER
                  Expanded(
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final c in colors)
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                textColor = c;
                              });
                            },
                            child: Container(
                              width: 28,
                              height: 28,
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: c,
                                border: Border.all(
                                  color: textColor == c
                                      ? Colors.white
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  /// ALIGN
                  IconButton(
                    icon: const Icon(Icons.format_align_center,
                        color: Colors.white),
                    onPressed: () {
                      setState(() {
                        if (align == TextAlign.center) {
                          align = TextAlign.left;
                        } else if (align == TextAlign.left) {
                          align = TextAlign.right;
                        } else {
                          align = TextAlign.center;
                        }
                      });
                    },
                  ),

                  /// BG TOGGLE
                  IconButton(
                    icon: const Icon(Icons.text_fields,
                        color: Colors.white),
                    onPressed: () {
                      setState(() {
                        bgColor = bgColor == Colors.transparent
                            ? Colors.black
                            : Colors.transparent;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
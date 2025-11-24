import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../logic/app_state.dart';
import 'components/sidebar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // --- Tool Descriptions Dictionary ---
  static const Map<String, String> toolDescriptions = {
    'Translate': 'Moves the image content by X (horizontal) and Y (vertical) pixels.',
    'Rotate': 'Rotates the image clockwise around its center.',
    'Zoom': 'Zooms into the center. Factor > 1.0 zooms in, < 1.0 zooms out.',
    'Skew': 'Distorts the image by slanting it along the X-axis (Shear).',
    'Flip H': 'Mirrors the image horizontally (Left <-> Right).',
    'Flip V': 'Mirrors the image vertically (Top <-> Bottom).',
    'Flip Both': 'Rotates the image 180 degrees.',
    'Negative': 'Inverts colors (White becomes Black). Used for analyzing details.',
    'Grayscale': 'Converts colors to shades of gray based on luminance.',
    'Log': 'Expands dark pixels to reveal details in shadows (Logarithmic Transform).',
    'Gamma': 'Adjusts brightness non-linearly (Power Law). Good for contrast correction.',
    'Bit Plane': 'Isolates a specific bit layer (0-7) to see hidden noise or structure.',
    'Gray Slice': 'Highlights pixels within a specific intensity range (Min-Max).',
    'Traditional': 'Applies a basic 3x3 Box Blur to reduce noise.',
    'Pyramidal': 'Applies a 5x5 Weighted Blur (Gaussian-like style).',
    'Circular': 'Applies a 5x5 Circular Blur, simulating an out-of-focus lens.',
    'Cone': 'Applies a 5x5 Cone Blur, preserving center details while smoothing edges.',
  };

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        // Gradient Background
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E1E1E), Color(0xFF121212)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: size.width < 900 ? 900 : size.width,
            height: size.height,
            child: Row(
              children: [
                Sidebar(
                  enabled: state.decodedImage != null,
                  onPick: () => context.read<AppState>().pickImage(),
                  onTool: (t) => _handleTool(context, t),
                ),
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Main Canvas
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF252526),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))
                            ],
                          ),
                          clipBehavior: Clip.hardEdge,
                          width: double.infinity,
                          height: double.infinity,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              if (state.isLoading)
                                const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
                              else if (state.displayBytes != null)
                                Image.memory(state.displayBytes!, fit: BoxFit.contain)
                              else
                                const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.image_search_rounded, size: 80, color: Colors.white10),
                                    SizedBox(height: 15),
                                    Text("Open an Image to Begin", style: TextStyle(color: Colors.white24, fontSize: 16)),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                      // Floating Status Bar
                      Positioned(
                        bottom: 40,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.black87,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: Text(state.status, style: const TextStyle(color: Colors.white, fontSize: 13)),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleTool(BuildContext ctx, String t) async {
    final app = ctx.read<AppState>();
    Map<String, dynamic> params = {};

    // Get the description for this tool
    String desc = toolDescriptions[t] ?? "Apply this filter?";

    // --- 1. Tools with Inputs ---
    if (t == 'Translate') {
      var res = await _dialog(ctx, t, desc, "X Offset", "Y Offset");
      if (res == null) return;
      params = {'x': int.tryParse(res[0]), 'y': int.tryParse(res[1])};
    } else if (t == 'Zoom') {
      var res = await _dialog(ctx, t, desc, "Factor (e.g. 1.5)", null);
      if (res == null) return;
      params = {'f': double.tryParse(res[0])};
    } else if (t == 'Rotate') {
      var res = await _dialog(ctx, t, desc, "Angle (Degrees)", null);
      if (res == null) return;
      params = {'a': int.tryParse(res[0])};
    } else if (t == 'Skew') {
      var res = await _dialog(ctx, t, desc, "Shear X (e.g. 0.5)", null);
      if (res == null) return;
      params = {'s': double.tryParse(res[0])};
    } else if (t == 'Gamma') {
      var res = await _dialog(ctx, t, desc, "Gamma (e.g. 0.5 or 2.2)", null);
      if (res == null) return;
      params = {'g': double.tryParse(res[0])};
    } else if (t == 'Bit Plane') {
      var res = await _dialog(ctx, t, desc, "Bit (0-7)", null);
      if (res == null) return;
      params = {'bit': int.tryParse(res[0])};
    } else if (t == 'Gray Slice') {
      var res = await _dialog(ctx, t, desc, "Min (0-255)", "Max (0-255)");
      if (res == null) return;
      params = {'min': int.tryParse(res[0]), 'max': int.tryParse(res[1])};
    }
    // --- 2. Tools without Inputs (Show Description Only) ---
    else {
      bool? confirm = await showDialog<bool>(
          context: ctx,
          builder: (c) => AlertDialog(
            backgroundColor: const Color(0xFF2D2D2D),
            title: Text(t, style: const TextStyle(color: Colors.white)),
            content: Text(desc, style: const TextStyle(color: Colors.white70)), // <--- Description Here
            actions: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: const Text("Cancel")),
              FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text("Apply")),
            ],
          )
      );
      if (confirm != true) return;
    }

    app.apply(t, params);
  }

  Future<List<String>?> _dialog(BuildContext ctx, String title, String desc, String l1, String? l2) {
    final c1 = TextEditingController();
    final c2 = TextEditingController();
    return showDialog<List<String>>(
        context: ctx,
        builder: (c) => AlertDialog(
          backgroundColor: const Color(0xFF2D2D2D),
          title: Text(title, style: const TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(desc, style: const TextStyle(fontSize: 13, color: Colors.white54)),
              const SizedBox(height: 20),
              _input(c1, l1),
              if (l2 != null) ...[const SizedBox(height: 10), _input(c2, l2)]
            ],
          ),
          actions: [
            TextButton(onPressed:()=>Navigator.pop(c), child:const Text("Cancel")),
            FilledButton(onPressed:()=>Navigator.pop(c,[c1.text,c2.text]), child:const Text("Apply"))
          ],
        ));
  }

  Widget _input(TextEditingController c, String label) {
    return TextField(
      controller: c,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Add this for Reset

class Sidebar extends StatelessWidget {
  final Function(String) onTool;
  final VoidCallback onPick;
  final bool enabled;

  const Sidebar({
    super.key,
    required this.onTool,
    required this.onPick,
    required this.enabled
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        border: Border(right: BorderSide(color: Colors.white10)),
      ),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 8, bottom: 20),
            child: Text("IMAGE TOOLBOX", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 1.5, color: Colors.white)),
          ),

          SizedBox(
            height: 45,
            child: FilledButton.icon(
              onPressed: onPick,
              icon: const Icon(Icons.add_photo_alternate, size: 18),
              label: const Text("Open Image"),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF007ACC),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),

          const SizedBox(height: 20),

          _section("GEOMETRY"),
          _tool("Translate", Icons.open_with),
          _tool("Rotate", Icons.rotate_right),
          _tool("Zoom", Icons.zoom_in),
          _tool("Skew", Icons.call_missed),
          _tool("Flip H", Icons.swap_horiz),
          _tool("Flip V", Icons.swap_vert),
          _tool("Flip Both", Icons.import_export),

          _section("TRANSFORMATIONS"),
          _tool("Negative", Icons.invert_colors),
          _tool("Log", Icons.functions),
          _tool("Gamma", Icons.ssid_chart),

          _section("SLICING"),
          _tool("Bit Plane", Icons.layers),
          _tool("Gray Slice", Icons.center_focus_strong),

          _section("SMOOTHING"),
          _tool("Traditional", Icons.grid_on),
          _tool("Pyramidal", Icons.change_history),
          _tool("Circular", Icons.blur_circular),
          _tool("Cone", Icons.eject),

          _section("INFO"),
          _tool("Grayscale", Icons.contrast),
          _tool("Stats", Icons.info_outline),

          const SizedBox(height: 20),
          const Divider(color: Colors.white10),
          _tool("Reset Image", Icons.restart_alt, isDestructive: true),

          // --- NEW: Button to Test Onboarding ---
          const SizedBox(height: 10),
          ListTile(
            dense: true,
            leading: const Icon(Icons.history, color: Colors.grey, size: 18),
            title: const Text("Reset Onboarding", style: TextStyle(color: Colors.grey, fontSize: 12)),
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('seen_onboarding', false);
              if(context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Onboarding Reset! Restart the app to see it."))
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _section(String t) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8, left: 10),
      child: Text(t, style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 1.2))
  );

  Widget _tool(String t, IconData i, {bool isDestructive = false}) => Container(
    margin: const EdgeInsets.only(bottom: 4),
    child: ListTile(
      dense: true,
      enabled: enabled || t == 'Reset Image', // Fixed logic to allow Reset Image even if disabled
      leading: Icon(i, color: isDestructive ? Colors.redAccent : Colors.white70, size: 18),
      title: Text(t, style: TextStyle(color: isDestructive ? Colors.redAccent : Colors.white, fontSize: 13)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      hoverColor: Colors.white.withOpacity(0.05),
      onTap: enabled || t == 'Reset Image'
          ? () => onTool(t == 'Reset Image' ? 'Reset' : t) // Map 'Reset Image' UI string to 'Reset' logic string
          : null,
    ),
  );
}
import 'package:flutter/material.dart';
import 'package:three_js/three_js.dart' as three;
import 'package:convert_gen/app/theme.dart';

/// Screen hosting the 3D canvas renderer powered by three_js.
class Canvas3DScreen extends StatefulWidget {
  const Canvas3DScreen({super.key});

  @override
  State<Canvas3DScreen> createState() => _Canvas3DScreenState();
}

class _Canvas3DScreenState extends State<Canvas3DScreen> {
  three.ThreeJS? threeJs;
  bool isInitialized = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _init3D();
  }

  void _init3D() {
    try {
      threeJs = three.ThreeJS(
        onSetupComplete: () {
          threeJs!.camera.position.z = 5;

          // Create spinning cube (represents visual 3D mesh model)
          final geometry = three.BoxGeometry(1.5, 1.5, 1.5);
          final material = three.MeshBasicMaterial.fromMap({'color': 0x7c6af7});
          final mesh = three.Mesh(geometry, material);
          threeJs!.scene.add(mesh);

          // Add rotating animation
          threeJs!.addAnimationEvent((double dt) {
            mesh.rotation.x += 0.01;
            mesh.rotation.y += 0.01;
          });

          setState(() {
            isInitialized = true;
          });
        },
        setup: () {
          threeJs!.scene.background = three.Color(0x0a0a0f);
        },
      );
    } catch (e) {
      setState(() {
        errorMessage =
            'Failed to initialize 3D OpenGL renderer: ${e.toString()}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.surfaceColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          '3D Component Preview',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        shape: const Border(
          bottom: BorderSide(color: AppTheme.borderColor, width: 1.0),
        ),
      ),
      body: Container(
        color: AppTheme.bgColor,
        child: errorMessage != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: AppTheme.errorColor,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        errorMessage!,
                        style: const TextStyle(color: AppTheme.textColor),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            : Stack(
                children: [
                  // three_js container renderer
                  if (threeJs != null) Positioned.fill(child: threeJs!.build()),

                  // Overlay properties/HUD
                  Positioned(
                    top: 16,
                    left: 16,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceColor.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppTheme.borderColor),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'HUD: 3D Scene Controls',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.accent2,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Engine: three_js (WebGL/OpenGL)\nMesh: BoxGeometry\nStatus: Rotating',
                            style: TextStyle(
                              color: AppTheme.mutedColor,
                              fontSize: 11,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

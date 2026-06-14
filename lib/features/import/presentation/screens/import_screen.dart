import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:convert_gen/app/theme.dart';
import '../bloc/import_cubit.dart';

/// Main entry workspace screen of Brillance Desktop.
class ImportScreen extends StatelessWidget {
  const ImportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ImportCubit(),
      child: Scaffold(
        body: Stack(
          children: [
            // Top Navigation Menu Action Row
            Positioned(
              top: 24,
              left: 24,
              right: 24,
              child: Row(
                children: [
                  const Icon(
                    Icons.flash_on,
                    color: AppTheme.accentColor,
                    size: 28,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'BRILLANCE',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      letterSpacing: 2.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Flexible(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Design System Button
                          TextButton.icon(
                            onPressed: () => context.push('/design_system'),
                            icon: const Icon(
                              Icons.palette_outlined,
                              color: AppTheme.accent2,
                              size: 18,
                            ),
                            label: const Text(
                              'Design System',
                              style: TextStyle(color: AppTheme.textColor),
                            ),
                          ),
                          const SizedBox(width: 12),

                          // 2D Canvas Button
                          TextButton.icon(
                            onPressed: () => context.push('/canvas'),
                            icon: const Icon(
                              Icons.brush_outlined,
                              color: AppTheme.accent2,
                              size: 18,
                            ),
                            label: const Text(
                              '2D Canvas',
                              style: TextStyle(color: AppTheme.textColor),
                            ),
                          ),
                          const SizedBox(width: 12),

                          // 3D Canvas Button
                          TextButton.icon(
                            onPressed: () => context.push('/canvas_3d'),
                            icon: const Icon(
                              Icons.view_in_ar_outlined,
                              color: AppTheme.accent2,
                              size: 18,
                            ),
                            label: const Text(
                              '3D Canvas',
                              style: TextStyle(color: AppTheme.textColor),
                            ),
                          ),
                          const SizedBox(width: 16),

                          // Settings Cog Button
                          IconButton(
                            onPressed: () => context.push('/settings'),
                            icon: const Icon(
                              Icons.settings_outlined,
                              color: AppTheme.textColor,
                            ),
                            tooltip: 'AI Engine Settings',
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Central Drag/Drop Upload Area
            Center(
              child: BlocConsumer<ImportCubit, ImportState>(
                listener: (context, state) {
                  if (state is ImportSuccess) {
                    // Navigate to Gallery Screen on successful parse
                    context.push(
                      '/gallery',
                      extra: {
                        'components': state.components,
                        'fileName': state.fileName,
                        'isSvg': state.isSvg,
                      },
                    );
                    context.read<ImportCubit>().clearImport();
                  }
                },
                builder: (context, state) {
                  if (state is ImportLoading) {
                    return const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator.adaptive(),
                        SizedBox(height: 16),
                        Text(
                          'Reading and parsing layout nodes...',
                          style: TextStyle(color: AppTheme.mutedColor),
                        ),
                      ],
                    );
                  }

                  return Container(
                    width: 640,
                    height: 380,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(16.0),
                      border: Border.all(
                        color: AppTheme.borderColor,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.accentColor.withOpacity(0.05),
                          blurRadius: 40,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16.0),
                        onTap: () =>
                            context.read<ImportCubit>().pickAndLoadFile(),
                        child: Padding(
                          padding: const EdgeInsets.all(40.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Upload Icon with animated rings effect
                              Container(
                                width: 80,
                                height: 80,
                                decoration: const BoxDecoration(
                                  color: AppTheme.surface2,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.cloud_upload_outlined,
                                  color: AppTheme.accentColor,
                                  size: 40,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Text(
                                'Import HTML or SVG layout file',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Click anywhere to browse files on your computer',
                                style: TextStyle(
                                  color: AppTheme.mutedColor,
                                  fontSize: 14.0,
                                ),
                              ),
                              const SizedBox(height: 32),

                              // Helper Tag chips row
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _buildFileTag(
                                    '.html',
                                    'HTML structure to Flutter Widgets',
                                  ),
                                  const SizedBox(width: 16),
                                  _buildFileTag(
                                    '.svg',
                                    'SVG vector to CustomPainter',
                                  ),
                                ],
                              ),

                              if (state is ImportError) ...[
                                const SizedBox(height: 20),
                                Text(
                                  state.message,
                                  style: const TextStyle(
                                    color: AppTheme.errorColor,
                                    fontSize: 12.0,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Bottom Brand Footer Info
            const Positioned(
              bottom: 24,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  'Powered by local Qwen2.5-Coder Model | Pure Offline Workspace',
                  style: TextStyle(color: AppTheme.mutedColor, fontSize: 11.0),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileTag(String ext, String desc) {
    return Tooltip(
      message: desc,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.surface2,
          borderRadius: BorderRadius.circular(6.0),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: Text(
          ext,
          style: const TextStyle(
            color: AppTheme.accent2,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:convert_gen/app/theme.dart';
import '../bloc/settings_cubit.dart';

/// Screen displaying Local AI configuration, FFI library status, and GGUF downloads.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SettingsCubit()..loadSettings(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppTheme.surfaceColor,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppTheme.textColor),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'App Settings & AI Engine',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          shape: const Border(
            bottom: BorderSide(color: AppTheme.borderColor, width: 1.0),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Local Inference Engine',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.accentColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Brillance runs AI models locally on your system using llama.cpp via dart:ffi bindings, keeping your design files private and functional offline.',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: AppTheme.mutedColor),
              ),
              const SizedBox(height: 24),

              BlocBuilder<SettingsCubit, SettingsState>(
                builder: (context, state) {
                  if (state is SettingsLoading) {
                    return const Center(
                      child: CircularProgressIndicator.adaptive(),
                    );
                  }

                  if (state is SettingsDownloading) {
                    final percentage = (state.progress * 100).toStringAsFixed(
                      1,
                    );
                    return Card(
                      color: AppTheme.surfaceColor,
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Downloading Qwen2.5-Coder (900MB)...',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text('$percentage%'),
                              ],
                            ),
                            const SizedBox(height: 12),
                            LinearProgressIndicator(
                              value: state.progress,
                              backgroundColor: AppTheme.surface2,
                              color: AppTheme.accentColor,
                              minHeight: 8,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Please do not close the application during download.',
                              style: TextStyle(
                                color: AppTheme.mutedColor,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (state is SettingsLoaded) {
                    return Column(
                      children: [
                        // FFI Engine Status Card
                        _buildStatusTile(
                          context,
                          title: 'llama.cpp FFI Bindings',
                          description: state.isFfiAvailable
                              ? 'FFI shared library (llama.dll/dylib) loaded successfully.'
                              : 'Could not load FFI bindings. Fallback compilation will be used.',
                          isOk: state.isFfiAvailable,
                        ),
                        const SizedBox(height: 16),

                        // Model GGUF Status Card
                        _buildStatusTile(
                          context,
                          title: 'Qwen2.5-Coder Model (1.5B GGUF)',
                          description: state.isModelPresent
                              ? 'Model file found on disk. Ready for offline generations.'
                              : 'Model is not downloaded. Inference will fallback to rule-based compiler.',
                          isOk: state.isModelPresent,
                          actions: [
                            if (!state.isModelPresent)
                              FilledButton.icon(
                                onPressed: () => context
                                    .read<SettingsCubit>()
                                    .downloadModel(),
                                icon: const Icon(Icons.download, size: 16),
                                label: const Text('Download Model (~900MB)'),
                              )
                            else
                              OutlinedButton.icon(
                                onPressed: () =>
                                    context.read<SettingsCubit>().deleteModel(),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 16,
                                  color: AppTheme.errorColor,
                                ),
                                label: const Text(
                                  'Delete Model',
                                  style: TextStyle(color: AppTheme.errorColor),
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 24),
                        // Storage Path details
                        Card(
                          color: AppTheme.surfaceColor,
                          child: ListTile(
                            leading: const Icon(
                              Icons.folder_open,
                              color: AppTheme.accent2,
                            ),
                            title: const Text('Storage Location'),
                            subtitle: Text(
                              state.modelPath,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  if (state is SettingsError) {
                    return Column(
                      children: [
                        Text(
                          'Error: ${state.message}',
                          style: const TextStyle(color: AppTheme.errorColor),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () =>
                              context.read<SettingsCubit>().loadSettings(),
                          child: const Text('Retry'),
                        ),
                      ],
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusTile(
    BuildContext context, {
    required String title,
    required String description,
    required bool isOk,
    List<Widget>? actions,
  }) {
    return Card(
      color: AppTheme.surfaceColor,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isOk
                      ? Icons.check_circle_outline
                      : Icons.warning_amber_rounded,
                  color: isOk ? AppTheme.successColor : AppTheme.errorColor,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15.0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: const TextStyle(
                          color: AppTheme.mutedColor,
                          fontSize: 13.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (actions != null && actions.isNotEmpty) ...[
              const SizedBox(height: 16),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: actions),
            ],
          ],
        ),
      ),
    );
  }
}

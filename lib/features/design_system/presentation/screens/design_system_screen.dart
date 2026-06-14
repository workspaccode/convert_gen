import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:convert_gen/app/theme.dart';
import '../bloc/design_system_cubit.dart';

/// Screen hosting the design system tokens generator and exports.
class DesignSystemScreen extends StatelessWidget {
  const DesignSystemScreen({super.key});

  /// Trigger export path dialog
  void _showExportDialog(BuildContext context, DesignSystemCubit cubit) {
    final pathController = TextEditingController(
      text: 'design_system_tokens.zip',
    );
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.surfaceColor,
          title: const Text('Export Design System Bundle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Enter target ZIP filename. This will bundle CSS variables, JSON tokens, and Flutter ThemeData code:',
                style: TextStyle(color: AppTheme.mutedColor, fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: pathController,
                decoration: const InputDecoration(
                  labelText: 'Zip Path / Name',
                  hintText: 'brand_tokens.zip',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppTheme.mutedColor),
              ),
            ),
            FilledButton(
              onPressed: () {
                cubit.exportZipBundle(pathController.text);
                Navigator.pop(dialogContext);
              },
              child: const Text('Export ZIP'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DesignSystemCubit(),
      child: Builder(
        builder: (context) {
          final cubit = context.read<DesignSystemCubit>();
          final state = context.watch<DesignSystemCubit>().state;

          if (state.exportMessage != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.exportMessage!),
                  backgroundColor: state.exportMessage!.contains('failed')
                      ? AppTheme.errorColor
                      : AppTheme.successColor,
                ),
              );
              cubit.clearExportMessage();
            });
          }

          return Scaffold(
            appBar: AppBar(
              backgroundColor: AppTheme.surfaceColor,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: AppTheme.textColor),
                onPressed: () => context.pop(),
              ),
              title: Text(
                'Design System Token Generator',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              actions: [
                IconButton(
                  icon: Icon(
                    state.isLightPreview
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                    color: AppTheme.textColor,
                  ),
                  onPressed: () => cubit.togglePreviewTheme(),
                  tooltip: 'Toggle Preview theme mode',
                ),
                IconButton(
                  icon: Icon(
                    state.isRTLPreview
                        ? Icons.format_textdirection_l_to_r_outlined
                        : Icons.format_textdirection_r_to_l_outlined,
                    color: AppTheme.textColor,
                  ),
                  onPressed: () => cubit.togglePreviewRTL(),
                  tooltip: 'Toggle RTL preview direction',
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () => _showExportDialog(context, cubit),
                  icon: const Icon(Icons.archive_outlined, size: 16),
                  label: const Text('Export Tokens'),
                ),
                const SizedBox(width: 16),
              ],
              shape: const Border(
                bottom: BorderSide(color: AppTheme.borderColor, width: 1.0),
              ),
            ),
            body: Row(
              children: [
                // 1. Left Control Panel: Inputs
                Container(
                  width: 320,
                  decoration: const BoxDecoration(
                    color: AppTheme.surfaceColor,
                    border: Border(
                      right: BorderSide(color: AppTheme.borderColor),
                    ),
                  ),
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Customize System',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 20),

                      // Brand name input
                      TextFormField(
                        initialValue: state.brandName,
                        decoration: const InputDecoration(
                          labelText: 'Brand / Application Name',
                        ),
                        onChanged: (val) =>
                            cubit.updateBrandName(val.isEmpty ? 'Brand' : val),
                      ),
                      const SizedBox(height: 16),

                      // Primary Color hex input
                      TextFormField(
                        initialValue: state.primaryColorHex,
                        decoration: const InputDecoration(
                          labelText: 'Primary Color Hex (6 char)',
                        ),
                        onChanged: (val) => cubit.updatePrimaryColor(
                          val.startsWith('#') ? val : '#$val',
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Preset type selector
                      DropdownButtonFormField<String>(
                        value: state.preset,
                        decoration: const InputDecoration(
                          labelText: 'Design System Preset',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'saas',
                            child: Text('SaaS / Modern'),
                          ),
                          DropdownMenuItem(
                            value: 'minimal',
                            child: Text('Minimalist Clean'),
                          ),
                          DropdownMenuItem(
                            value: 'corporate',
                            child: Text('Corporate Professional'),
                          ),
                          DropdownMenuItem(
                            value: 'mobile',
                            child: Text('Mobile Fluid'),
                          ),
                          DropdownMenuItem(
                            value: 'ai',
                            child: Text('Cyberpunk AI / Bold'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) cubit.updatePreset(val);
                        },
                      ),
                    ],
                  ),
                ),

                // 2. Center Workspace: Live Preview panel
                Expanded(
                  child: Container(
                    color: state.isLightPreview
                        ? const Color(0xFFF8F9FA)
                        : AppTheme.bgColor,
                    padding: const EdgeInsets.all(32.0),
                    child: state.tokens == null
                        ? const Center(
                            child: CircularProgressIndicator.adaptive(),
                          )
                        : Directionality(
                            textDirection: state.isRTLPreview
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                            child: ListView(
                              children: [
                                // Title Banner
                                Text(
                                  '${state.tokens!.brandName} Style Tokens',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: state.isLightPreview
                                        ? Colors.black87
                                        : Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 24),

                                // Color scale shades row
                                _buildPreviewHeader(
                                  'Color Scale Palette (50 - 900)',
                                  state.isLightPreview,
                                ),
                                const SizedBox(height: 12),
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: state.tokens!.colors.entries.map((
                                      entry,
                                    ) {
                                      final shadeColor = _parseColor(
                                        entry.value,
                                      );
                                      final isShadeLight =
                                          shadeColor.computeLuminance() > 0.5;
                                      return Container(
                                        width: 90,
                                        height: 80,
                                        margin: const EdgeInsets.only(right: 8),
                                        decoration: BoxDecoration(
                                          color: shadeColor,
                                          borderRadius: BorderRadius.circular(
                                            6.0,
                                          ),
                                        ),
                                        padding: const EdgeInsets.all(8.0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            Text(
                                              entry.key.split('-').last,
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: isShadeLight
                                                    ? Colors.black54
                                                    : Colors.white70,
                                              ),
                                            ),
                                            Text(
                                              entry.value,
                                              style: TextStyle(
                                                fontSize: 9,
                                                fontFamily: 'monospace',
                                                color: isShadeLight
                                                    ? Colors.black45
                                                    : Colors.white54,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),

                                const SizedBox(height: 32),
                                // Typography list
                                _buildPreviewHeader(
                                  'Typography Scale',
                                  state.isLightPreview,
                                ),
                                const SizedBox(height: 12),
                                ...state.tokens!.typography.entries.map((
                                  entry,
                                ) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 8.0),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 120,
                                          child: Text(
                                            entry.key,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: state.isLightPreview
                                                  ? Colors.black54
                                                  : Colors.white54,
                                              fontFamily: 'monospace',
                                            ),
                                          ),
                                        ),
                                        Text(
                                          'The quick brown fox jumps (${entry.value.toStringAsFixed(0)}px)',
                                          style: TextStyle(
                                            fontSize: entry.value,
                                            color: state.isLightPreview
                                                ? Colors.black87
                                                : Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),

                                const SizedBox(height: 32),
                                // Spacings and Radii preview row
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _buildPreviewHeader(
                                            'Spacing Values',
                                            state.isLightPreview,
                                          ),
                                          const SizedBox(height: 12),
                                          ...state.tokens!.spacing.entries.map((
                                            entry,
                                          ) {
                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: 8.0,
                                              ),
                                              child: Row(
                                                children: [
                                                  Text(
                                                    '${entry.key}: ',
                                                    style: TextStyle(
                                                      color:
                                                          state.isLightPreview
                                                          ? Colors.black54
                                                          : Colors.white54,
                                                      fontFamily: 'monospace',
                                                    ),
                                                  ),
                                                  Container(
                                                    width: entry.value,
                                                    height: 8,
                                                    color: _parseColor(
                                                      state.primaryColorHex,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    '${entry.value}px',
                                                    style: TextStyle(
                                                      color:
                                                          state.isLightPreview
                                                          ? Colors.black87
                                                          : Colors.white,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          }),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 32),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _buildPreviewHeader(
                                            'Border Radius Map',
                                            state.isLightPreview,
                                          ),
                                          const SizedBox(height: 12),
                                          ...state.tokens!.borderRadius.entries.map((
                                            entry,
                                          ) {
                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: 8.0,
                                              ),
                                              child: Row(
                                                children: [
                                                  Text(
                                                    '${entry.key}: ',
                                                    style: TextStyle(
                                                      color:
                                                          state.isLightPreview
                                                          ? Colors.black54
                                                          : Colors.white54,
                                                      fontFamily: 'monospace',
                                                    ),
                                                  ),
                                                  Container(
                                                    width: 40,
                                                    height: 24,
                                                    decoration: BoxDecoration(
                                                      color: _parseColor(
                                                        state.primaryColorHex,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            entry.value,
                                                          ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    '${entry.value}px',
                                                    style: TextStyle(
                                                      color:
                                                          state.isLightPreview
                                                          ? Colors.black87
                                                          : Colors.white,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          }),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPreviewHeader(String text, bool isLight) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: isLight ? Colors.black45 : AppTheme.accent2,
          ),
        ),
        const SizedBox(height: 4),
        Container(width: 40, height: 2, color: AppTheme.accentColor),
      ],
    );
  }

  Color _parseColor(String hex) {
    final clean = hex.replaceAll('#', '').trim();
    if (clean.length == 6) return Color(int.parse('FF$clean', radix: 16));
    if (clean.length == 8) return Color(int.parse(clean, radix: 16));
    return Colors.purple;
  }
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as path;

import '../../../../api/model/extension.dart';
import '../../../../util/util.dart';
import '../controllers/extension_controller.dart';

class ExtensionCard extends StatelessWidget {
  const ExtensionCard({
    super.key,
    required this.item,
    required this.busy,
    this.onTap,
    this.onToggle,
    this.onOpenSetting,
    this.onDelete,
  });

  final ExtensionListItem item;
  final bool busy;
  final VoidCallback? onTap;
  final Future<void> Function(bool value)? onToggle;
  final VoidCallback? onOpenSetting;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final installed = item.installed!;

    final content = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCardIcon(installed),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.author} - v${item.version}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Transform.scale(
                scale: 0.82,
                child: Switch(
                  value: !installed.disabled,
                  onChanged: busy || onToggle == null
                      ? null
                      : (value) async {
                          await onToggle!(value);
                        },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (installed.settings?.isNotEmpty == true)
                IconButton(
                  tooltip: 'setting'.tr,
                  onPressed: busy ? null : onOpenSetting,
                  icon: const Icon(Icons.settings),
                ),
              IconButton(
                tooltip: 'delete'.tr,
                onPressed: busy ? null : onDelete,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ],
      ),
    );

    if (onTap == null) return content;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: content,
    );
  }

  Widget _buildCardIcon(Extension extension) {
    final image = extension.icon.isEmpty
        ? Image.asset('assets/extension/default_icon.png', width: 42, height: 42)
        : Image.file(
            extension.devMode
                ? File(path.join(extension.devPath, extension.icon))
                : File(path.join(
                    Util.getStorageDir(),
                    'extensions',
                    extension.identity,
                    extension.icon,
                  )),
            width: 42,
            height: 42,
            errorBuilder: (_, __, ___) => Image.asset(
              'assets/extension/default_icon.png',
              width: 42,
              height: 42,
            ),
          );

    return ClipRRect(borderRadius: BorderRadius.circular(8), child: image);
  }
}
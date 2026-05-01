import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:rounded_loading_button_plus/rounded_loading_button.dart';

import '../../../../api/api.dart';
import '../../../../api/model/extension.dart';
import '../../../../api/model/install_extension.dart';
import '../../../../api/model/update_extension_settings.dart';
import '../../../../util/message.dart';
import '../../../../util/util.dart';
import '../../../views/icon_button_loading.dart';
import '../../../views/responsive_builder.dart';
import '../controllers/extension_controller.dart';
import 'extension_card.dart';

class ExtensionView extends GetView<ExtensionController> {
  ExtensionView({Key? key}) : super(key: key);

  final _installUrlController = TextEditingController();
  final _installBtnController = IconButtonLoadingController();

  Future<void> _doInstall() async {
    final url = _installUrlController.text.trim();
    if (url.isEmpty) {
      return;
    }
    if (controller.busyExtensionIds
        .contains(ExtensionController.manualInstallBusyKey)) {
      return;
    }
    _installBtnController.start();
    try {
      await controller.installFromUrl(url, devInstall: true);
      showMessage('tip'.tr, 'extensionInstallSuccess'.tr);
    } catch (e) {
      showErrorMessage(e);
    } finally {
      _installBtnController.stop();
    }
  }

  Future<void> _installFromFolder() async {
    if (controller.busyExtensionIds
        .contains(ExtensionController.manualInstallBusyKey)) {
      return;
    }
    final dir = await FilePicker.platform.getDirectoryPath();
    if (dir == null) return;
    try {
      await controller.installFromUrl(dir, devInstall: true);
      showMessage('tip'.tr, 'extensionInstallSuccess'.tr);
    } catch (e) {
      showErrorMessage(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = Get.rootDelegate.arguments();
    if (args is InstallExtension && !controller.pendingInstallHandled) {
      controller.pendingInstallHandled = true;
      _installUrlController.text = args.url;
      WidgetsBinding.instance.addPostFrameCallback((_) => _doInstall());
    }

    return Scaffold(
      body: SafeArea(
        child: Obx(
          () => RefreshIndicator(
            onRefresh: () => controller.loadInstalled(refreshUpdates: false),
            child: ListView(
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveBuilder.isNarrow(context) ? 16 : 24,
                vertical: 20,
              ),
              children: [
                Row(
                  children: [
                    Text(
                      'extensionInstalledSection'.tr,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: controller.toggleInstallTools,
                      icon: const Icon(Icons.folder_open),
                      label: Text('extensionLoadLocal'.tr),
                    ),
                    IconButton(
                      tooltip: 'update'.tr,
                      onPressed: () =>
                          controller.loadInstalled(refreshUpdates: false),
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                if (controller.showInstallTools.value) ...[
                  const SizedBox(height: 12),
                  _buildInstallPanel(context),
                ],
                const SizedBox(height: 12),
                _buildInstalledGrid(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstallPanel(BuildContext context) {
    final isNarrow = ResponsiveBuilder.isNarrow(context);

    return isNarrow
        ? Column(
            children: [
              TextField(
                controller: _installUrlController,
                decoration: InputDecoration(
                  isDense: true,
                  labelText: 'extensionLoadLocal'.tr,
                  hintText: 'D:\\path\\to\\extension',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButtonLoading(
                    controller: _installBtnController,
                    onPressed: _doInstall,
                    icon: const Icon(Icons.download),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'extensionLoadLocal'.tr,
                    onPressed: _installFromFolder,
                    icon: const Icon(Icons.folder_open),
                  ),
                ],
              ),
            ],
          )
        : Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _installUrlController,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: 'extensionLoadLocal'.tr,
                    hintText: 'D:\\path\\to\\extension',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconButtonLoading(
                controller: _installBtnController,
                onPressed: _doInstall,
                icon: const Icon(Icons.download),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'extensionLoadLocal'.tr,
                onPressed: _installFromFolder,
                icon: const Icon(Icons.folder_open),
              ),
            ],
          );
  }

  Widget _buildInstalledGrid(BuildContext context) {
    final items = controller.installedExtensions
        .map((ext) => ExtensionListItem(installed: ext))
        .toList();
    final loading = controller.loadingInstalled.value;
    if (loading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text('extensionInstalledEmpty'.tr),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 1320
            ? 4
            : width >= 980
                ? 3
                : width >= 700
                    ? 2
                    : 1;
        const cardHeight = 180.0;
        final childAspectRatio = (width / crossAxisCount) / cardHeight;

        return GridView.builder(
          itemCount: items.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: childAspectRatio,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            final installed = item.installed!;
            final busy = controller.busyExtensionIds.contains(item.id);
            return ExtensionCard(
              item: item,
              busy: busy,
              onTap: null,
              onToggle: (value) async {
                try {
                  await controller.toggleExtension(installed, value);
                } catch (e) {
                  showErrorMessage(e);
                }
              },
              onOpenSetting:
                  installed.settings?.isNotEmpty == true ? () => _showSettingDialog(installed) : null,
              onDelete: () => _showDeleteDialog(installed),
            );
          },
        );
      },
    );
  }

  Future<void> _showSettingDialog(Extension extension) async {
    final formKey = GlobalKey<FormBuilderState>();
    final confrimController = RoundedLoadingButtonController();

    return showDialog<void>(
      context: Get.context!,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        content: Builder(builder: (context) {
          final height = MediaQuery.of(context).size.height;
          final width = MediaQuery.of(context).size.width;

          return SizedBox(
            height: height * 0.75,
            width: width,
            child: FormBuilder(
              key: formKey,
              child: Column(children: [
                Text('setting'.tr),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: extension.settings!.map((e) {
                        final settingItem = _buildSettingItem(e);

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            SizedBox(
                              width: 20,
                              child: e.description.isEmpty
                                  ? null
                                  : Tooltip(
                                      message: e.description,
                                      child: const CircleAvatar(
                                        radius: 10,
                                        backgroundColor: Colors.grey,
                                        child:
                                            Icon(Icons.question_mark, size: 10),
                                      ),
                                    ),
                            ).paddingOnly(right: 10),
                            Expanded(child: settingItem),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ]),
            ),
          );
        }),
        actions: [
          ConstrainedBox(
            constraints: BoxConstraints.tightFor(
              width: Get.theme.buttonTheme.minWidth,
              height: Get.theme.buttonTheme.height,
            ),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(shape: const StadiumBorder())
                  .copyWith(
                backgroundColor:
                    WidgetStateProperty.all(Get.theme.colorScheme.surface),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('cancel'.tr),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints.tightFor(
              width: Get.theme.buttonTheme.minWidth,
              height: Get.theme.buttonTheme.height,
            ),
            child: RoundedLoadingButton(
              color: Get.theme.colorScheme.secondary,
              onPressed: () async {
                try {
                  confrimController.start();
                  if (formKey.currentState?.saveAndValidate() == true) {
                    await updateExtensionSettings(
                      extension.identity,
                      UpdateExtensionSettings(
                          settings: formKey.currentState!.value),
                    );
                    await controller.loadInstalled(refreshUpdates: false);
                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop();
                    }
                  }
                } catch (e) {
                  showErrorMessage(e);
                } finally {
                  confrimController.reset();
                }
              },
              controller: confrimController,
              child: Text('confirm'.tr),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem(Setting setting) {
    final requiredValidator =
        setting.required ? FormBuilderValidators.required() : null;

    Widget buildTextField(TextInputFormatter? inputFormatter,
        FormFieldValidator<String>? validator, TextInputType? keyBoardType) {
      return FormBuilderTextField(
        name: setting.name,
        decoration: InputDecoration(labelText: setting.title),
        initialValue: setting.value?.toString(),
        inputFormatters: inputFormatter != null ? [inputFormatter] : null,
        keyboardType: keyBoardType,
        validator: FormBuilderValidators.compose([
          requiredValidator,
          validator,
        ].where((e) => e != null).map((e) => e!).toList()),
      );
    }

    Widget buildDropdown() {
      return FormBuilderDropdown<String>(
        name: setting.name,
        decoration: InputDecoration(labelText: setting.title),
        initialValue: setting.value?.toString(),
        validator: FormBuilderValidators.compose([
          requiredValidator,
        ].where((e) => e != null).map((e) => e!).toList()),
        items: setting.options!
            .map((e) => DropdownMenuItem(
                  value: e.value.toString(),
                  child: Text(e.label),
                ))
            .toList(),
      );
    }

    switch (setting.type) {
      case SettingType.string:
        return setting.options?.isNotEmpty == true
            ? buildDropdown()
            : buildTextField(null, null, null);
      case SettingType.number:
        return setting.options?.isNotEmpty == true
            ? buildDropdown()
            : buildTextField(
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*')),
                FormBuilderValidators.numeric(),
                const TextInputType.numberWithOptions(decimal: true),
              );
      case SettingType.boolean:
        return FormBuilderSwitch(
          name: setting.name,
          initialValue: (setting.value as bool?) ?? false,
          title: Text(setting.title),
          validator: requiredValidator,
        );
    }
  }

  void _showDeleteDialog(Extension extension) {
    showDialog(
      context: Get.context!,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text('extensionDelete'.tr),
        actions: [
          TextButton(
            child: Text('cancel'.tr),
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
          TextButton(
            child: Text(
              'confirm'.tr,
              style: const TextStyle(color: Colors.redAccent),
            ),
            onPressed: () async {
              try {
                await controller.removeExtension(extension);
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              } catch (e) {
                showErrorMessage(e);
              }
            },
          ),
        ],
      ),
    );
  }
}

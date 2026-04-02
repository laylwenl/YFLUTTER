import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 级联选择组件
class YCascader extends StatefulWidget {
  const YCascader({
    required this.options,
    super.key,
    this.value,
    this.onChanged,
    this.placeholder = '请选择',
  });

  final List<YCascaderOption> options;
  final List<String>? value;
  final ValueChanged<List<String>>? onChanged;
  final String placeholder;

  @override
  State<YCascader> createState() => _YCascaderState();
}

class _YCascaderState extends State<YCascader> {
  List<String> selectedValues = [];

  @override
  void initState() {
    super.initState();
    selectedValues = widget.value ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayText = selectedValues.isEmpty ? widget.placeholder : selectedValues.join(' / ');

    return GestureDetector(
      onTap: () => _showPicker(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
          border: Border.all(
            color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider,
          ),
          borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                displayText,
                style: TextStyle(
                  fontSize: 16,
                  color: selectedValues.isEmpty
                      ? YDesignTokens.textPlaceholder
                      : (isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody),
                ),
              ),
            ),
            const Icon(
              Icons.arrow_drop_down_rounded,
              color: YDesignTokens.textPlaceholder,
            ),
          ],
        ),
      ),
    );
  }

  void _showPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _CascaderPicker(
        options: widget.options,
        selectedValues: selectedValues,
        onConfirm: (values) {
          setState(() => selectedValues = values);
          widget.onChanged?.call(values);
        },
      ),
    );
  }
}

class _CascaderPicker extends StatefulWidget {
  const _CascaderPicker({
    required this.options,
    required this.selectedValues,
    required this.onConfirm,
  });

  final List<YCascaderOption> options;
  final List<String> selectedValues;
  final ValueChanged<List<String>> onConfirm;

  @override
  State<_CascaderPicker> createState() => _CascaderPickerState();
}

class _CascaderPickerState extends State<_CascaderPicker> {
  List<String> tempValues = [];

  @override
  void initState() {
    super.initState();
    tempValues = List.from(widget.selectedValues);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 400,
      decoration: BoxDecoration(
        color: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(YDesignTokens.radiusL),
        ),
      ),
      child: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: Row(
              children: _buildColumns(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: YDesignTokens.spacingM, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          const Text('请选择', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          TextButton(
            onPressed: () {
              widget.onConfirm(tempValues);
              Navigator.pop(context);
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildColumns() {
    final columns = <Widget>[];
    List<YCascaderOption> currentOptions = widget.options;
    int level = 0;

    while (currentOptions.isNotEmpty) {
      final selectedValue = level < tempValues.length ? tempValues[level] : null;

      final levelForClosure = level;
      final optionsForLevel = currentOptions;

      columns.add(
        Expanded(
          child: ListView.builder(
            itemCount: optionsForLevel.length,
            itemBuilder: (context, index) {
              final option = optionsForLevel[index];
              final isSelected = option.value == selectedValue;

              return ListTile(
                title: Text(
                  option.label,
                  style: TextStyle(
                    color: isSelected ? YDesignTokens.primary : null,
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                  ),
                ),
                trailing: isSelected ? const Icon(Icons.check, color: YDesignTokens.primary, size: 16) : null,
                onTap: () {
                  setState(() {
                    tempValues = tempValues.sublist(0, levelForClosure);
                    tempValues.add(option.value);
                  });
                },
              );
            },
          ),
        ),
      );

      if (selectedValue != null) {
        final selectedOption = optionsForLevel.firstWhere(
          (opt) => opt.value == selectedValue,
          orElse: () => optionsForLevel.first,
        );
        currentOptions = selectedOption.children ?? [];
        level++;
      } else {
        break;
      }
    }

    return columns;
  }
}

class YCascaderOption {
  const YCascaderOption({
    required this.label,
    required this.value,
    this.children,
  });

  final String label;
  final String value;
  final List<YCascaderOption>? children;
}

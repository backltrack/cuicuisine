import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../generated/l10n.dart';
import '../../themes/theme_mgr.dart';
import 'package:flutter_alarm_clock/flutter_alarm_clock.dart';

import '../../models/data_model.dart';
import '../../themes/colors.dart';
import '../core_widgets/section_card.dart';

class RecipeStepsWidget extends StatefulWidget {
  final List<RecipeStep> steps;
  final VoidCallback? onEdit;
  const RecipeStepsWidget({super.key, required this.steps, this.onEdit});

  @override
  _RecipeStepsWidgetState createState() => _RecipeStepsWidgetState();
}

class _RecipeStepsWidgetState extends State<RecipeStepsWidget> {
  static final bool _timerAvailable = !kIsWeb && Platform.isAndroid;

  double _textSize = 16;

  final List<QuillController> controllers = [];

  @override
  void dispose() {
    for (QuillController controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    for (QuillController controller in controllers) {
      controller.dispose();
    }
    controllers.clear();
    for (var step in widget.steps) {
      controllers.add(QuillController(
        document: step.step.isNotEmpty ? Document.fromJson(jsonDecode(step.step)) : Document(),
        selection: const TextSelection.collapsed(offset: 0),
        readOnly: true
      ));
    }

    return SectionCard(
      title: S.of(context).steps_widget_title,
      icon: FontAwesomeIcons.listOl,
      onEdit: widget.onEdit,
      actions: [
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: const FaIcon(FontAwesomeIcons.magnifyingGlassMinus, size: 18),
          onPressed: () => setState(() => _textSize = _textSize > 12 ? _textSize - 2.0 : _textSize),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: const FaIcon(FontAwesomeIcons.magnifyingGlassPlus, size: 18),
          onPressed: () => setState(() => _textSize = _textSize < 24 ? _textSize + 2.0 : _textSize),
        ),
      ],
      child: Column(
        children: [
          // generate steps
          SizedBox(
            width: double.infinity,
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
              children: List<Widget>.generate(widget.steps.length, (index) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                            "${S.of(context).steps_widget_step} ${index+1}",
                            style: ThemeMgr.getTheme(context)!.textTheme.displaySmall
                        ),
                        // the timer opens the Android clock app: the plugin only exists there
                        if (widget.steps[index].time > 0 && _timerAvailable)
                          IconButton(
                            onPressed: () {
                              FlutterAlarmClock.createTimer(length: widget.steps[index].time * 60);
                            },
                            icon: const FaIcon(FontAwesomeIcons.stopwatch)
                          )
                      ],
                    ),
                    const SizedBox(height: 4),
                    QuillEditor.basic(
                      controller: controllers[index],
                      config: QuillEditorConfig(
                        checkBoxReadOnly: false,
                        padding: EdgeInsetsGeometry.all(4.0),
                        customStyles: DefaultStyles(
                          link: DefaultStyles.getInstance(context).link!.copyWith(
                            decoration: TextDecoration.underline,
                            color: StatusColors.link
                          ),
                          paragraph: DefaultTextBlockStyle(
                            DefaultStyles.getInstance(context).paragraph!.style.merge(
                              TextStyle(
                                fontSize: _textSize
                              )
                            ),
                            HorizontalSpacing(0, 0),
                            VerticalSpacing(0, 0),
                            VerticalSpacing(0, 0),
                            null
                          ),
                          lists: DefaultListBlockStyle(
                            DefaultStyles.getInstance(context).lists!.style.merge(
                              TextStyle(
                                fontSize: _textSize
                              )
                            ),
                            HorizontalSpacing(0, 0),
                            VerticalSpacing(0, 0),
                            VerticalSpacing(0, 0),
                            null,
                            null
                          )
                        )
                      ),
                    ),

                    if (index < widget.steps.length - 1) const SizedBox(height: 20)
                  ],
                );
              })
            )
          )
        ],
      )
    );
  }
}

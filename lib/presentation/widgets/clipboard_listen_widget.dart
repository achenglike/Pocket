import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:oktoast/oktoast.dart';

import '../cubits/clipboard/clipboard_cubit.dart';
import '../cubits/tasks/url_parsing_cubit.dart';

class ClipboardListenWidget extends HookWidget {
  final Widget child;

  const ClipboardListenWidget(this.child, {super.key});

  @override
  Widget build(BuildContext context) {
    final clipboardCubit = context.read<ClipboardCubit>();

    useEffect(() {
      final subscription = clipboardCubit.stream.listen((state) {
        if (state is ClipboardValue) {
          confirmCollect(context, state.info, state.url);
        }
      });

      return subscription.cancel;
    }, [clipboardCubit]);

    return child;
  }
}

Future<void> confirmCollect(
    BuildContext context, String info, String url) async {
  bool? collect =
      await _showConfirmDialog(context, _fmtTips(context, info, url));
  if (collect == true) {
    BlocProvider.of<UrlParsingCubit>(context).commitTaskUrl(url);
    showToast('collect to task');
  }
}

Future<bool?> _showConfirmDialog(BuildContext context, RichText info) {
  return showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        content: info,
        actions: <Widget>[
          TextButton(
            child: const Text("cancel"),
            onPressed: () => Navigator.of(context).pop(), // 关闭对话框
          ),
          TextButton(
            child: const Text("ok"),
            onPressed: () {
              //关闭对话框并返回true
              Navigator.of(context).pop(true);
            },
          ),
        ],
      );
    },
  );
}

RichText _fmtTips(BuildContext context, String info, String url) {
  final parts = info.split(url);

  if (parts.length > 1) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: "collect link from: ${parts[0]}",
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSecondaryContainer),
          ),
          TextSpan(
            text: url,
            style: TextStyle(color: Theme.of(context).colorScheme.primary),
          ),
          TextSpan(
            text: parts[1],
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSecondaryContainer),
          ),
        ],
      ),
    );
  } else {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'collect:',
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSecondaryContainer),
          ),
          TextSpan(
            text: url,
            style: TextStyle(color: Theme.of(context).colorScheme.primary),
          ),
        ],
      ),
    );
  }
}

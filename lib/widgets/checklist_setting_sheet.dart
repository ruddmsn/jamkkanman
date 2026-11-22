import 'package:flutter/material.dart';

class ChecklistSettingSheet extends StatefulWidget {
  final String initialTitle;
  final Future<void> Function(String newTitle) onUpdate;
  final Future<void> Function() onDelete;

  const ChecklistSettingSheet({
    super.key,
    required this.initialTitle,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<ChecklistSettingSheet> createState() => _ChecklistSettingSheetState();
}

class _ChecklistSettingSheetState extends State<ChecklistSettingSheet> {
  late final TextEditingController _titleController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _titleController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  // 비어있지 않고 기존 제목에서 변경된 경우에만 완료 활성화
  bool get _canComplete {
    final trimmed = _titleController.text.trim();
    return trimmed.isNotEmpty && trimmed != widget.initialTitle.trim();
  }

  Future<void> _handleComplete() async {
    if (_isSubmitting || !_canComplete) return;
    final trimmed = _titleController.text.trim();

    setState(() => _isSubmitting = true);
    await widget.onUpdate(trimmed);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _handleDelete() async {
    if (_isSubmitting) return;

    setState(() => _isSubmitting = true);
    await widget.onDelete();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(32, 24, 32, 36 + bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 상단 헤더: 완료 | 설정 | 삭제
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: _canComplete ? _handleComplete : null,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                  child: Text(
                    '완료',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: _canComplete
                          ? const Color(0xFF0099C3)
                          : const Color(0xFFA9A9A9),
                    ),
                  ),
                ),
              ),
              const Text(
                '설정',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF333333),
                ),
              ),
              GestureDetector(
                onTap: _handleDelete,
                behavior: HitTestBehavior.opaque,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                  child: Text(
                    '삭제',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFFE53935),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 36),

          // 체크리스트 제목 입력칸
          TextField(
            controller: _titleController,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _handleComplete(),
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF333333),
            ),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: Color(0xFFB5B9C4),
                  width: 1.2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: Color(0xFF0099C3),
                  width: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
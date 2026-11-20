import 'package:flutter/material.dart';

class AddChecklistSheet extends StatefulWidget {
  final Function(String title) onAdd;

  const AddChecklistSheet({super.key, required this.onAdd});

  @override
  State<AddChecklistSheet> createState() => _AddChecklistSheetState();
}

class _AddChecklistSheetState extends State<AddChecklistSheet> {
  final TextEditingController _controller = TextEditingController();
  bool _hasText = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // 입력값 전달 후 시트 닫기
  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    widget.onAdd(text);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      height: screenHeight * 0.2 + bottomInset,
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // 상단 헤더 (닫기 / 제목 / 완료)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(
                  Icons.close,
                  size: 24,
                  color: Color(0xFF757575),
                ),
              ),
              const Text(
                '추가하기',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF222222),
                ),
              ),
              GestureDetector(
                onTap: _hasText ? _submit : null,
                child: Text(
                  '완료',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: _hasText
                        ? const Color(0xFF0099C3)
                        : const Color(0xFFA9A9A9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 36),

          // 체크리스트 제목 입력창
          TextField(
            controller: _controller,
            autofocus: true,
            onChanged: (value) {
              setState(() {
                _hasText = value.trim().isNotEmpty;
              });
            },
            onSubmitted: (_) => _submit(),
            style: const TextStyle(fontSize: 14, color: Color(0xFF222222)),
            decoration: InputDecoration(
              hintText: '잠깐만! 어떤 체크리스트를 만들까요?',
              hintStyle: const TextStyle(
                fontSize: 13,
                color: Color(0xFFA9A9A9),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFBDBDBD)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFBDBDBD)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
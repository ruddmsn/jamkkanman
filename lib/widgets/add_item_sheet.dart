import 'package:flutter/material.dart';

class AddItemSheet extends StatefulWidget {
  final Future<void> Function(List<String> names) onAdd;

  const AddItemSheet({
    super.key,
    required this.onAdd,
  });

  @override
  State<AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends State<AddItemSheet> {
  // 처음 열릴 때는 입력 칸 1개만 생성
  final List<TextEditingController> _controllers = [TextEditingController()];
  final List<FocusNode> _focusNodes = [FocusNode()];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_focusNodes.isNotEmpty) {
        _focusNodes.first.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  // 왼쪽 '+' 아이콘을 누르면 새 입력 칸 추가
  void _addInputField() {
    setState(() {
      _controllers.add(TextEditingController());
      _focusNodes.add(FocusNode());
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_focusNodes.isNotEmpty) {
        _focusNodes.last.requestFocus();
      }
    });
  }

  Future<void> _handleComplete() async {
    if (_isSaving) return;

    // 아무것도 적지 않았거나 공백만 있는 입력 칸은 제외
    final validNames = _controllers
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    if (validNames.isEmpty) {
      if (mounted) Navigator.pop(context);
      return;
    }

    setState(() => _isSaving = true);
    try {
      await widget.onAdd(validNames);
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 상단 헤더: X  추가하기  완료
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.close,
                    color: Color(0xFF7A8189),
                    size: 24,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const Text(
                  '추가하기',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2B2F33),
                  ),
                ),
                GestureDetector(
                  onTap: _isSaving ? null : _handleComplete,
                  child: Text(
                    '완료',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: _isSaving
                          ? const Color(0xFFB0B7BF)
                          : const Color(0xFF7A8189),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 입력 칸 목록
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _controllers.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return Row(
                    children: [
                      InkWell(
                        onTap: _addInputField,
                        borderRadius: BorderRadius.circular(20),
                        child: const Padding(
                          padding: EdgeInsets.all(6.0),
                          child: Icon(
                            Icons.add,
                            size: 22,
                            color: Color(0xFF7A8189),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _controllers[index],
                          focusNode: _focusNodes[index],
                          textInputAction: TextInputAction.next,
                          onSubmitted: (_) => _addInputField(),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF2B2F33),
                          ),
                          decoration: InputDecoration(
                            hintText: '잠깐만! 무엇을 챙겨야 하나요?',
                            hintStyle: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF9AA1A9),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 13,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(0xFFB5BCC4),
                                width: 1.0,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(0xFF0099C3),
                                width: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AlarmSheet extends StatefulWidget {
  final String? initialAlarm;
  final Function(String alarmTime) onSave;

  const AlarmSheet({
    super.key,
    this.initialAlarm,
    required this.onSave,
  });

  @override
  State<AlarmSheet> createState() => _AlarmSheetState();
}

class _AlarmSheetState extends State<AlarmSheet> {
  final List<String> _periods = ['오전', '오후'];
  // 12시간제 순서: 12시(자정/정오)부터 시작해서 1~11시
  final List<int> _hours = [12, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11];

  int _selectedPeriodIndex = 0; // 0: 오전, 1: 오후
  int _selectedHourIndex = 0; // 0: 12시
  int _selectedMinute = 0; // 0 ~ 59

  late FixedExtentScrollController _periodController;
  late FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;

  @override
  void initState() {
    super.initState();
    _parseInitialAlarm();
    _periodController =
        FixedExtentScrollController(initialItem: _selectedPeriodIndex);
    _hourController =
        FixedExtentScrollController(initialItem: _selectedHourIndex);
    _minuteController =
        FixedExtentScrollController(initialItem: _selectedMinute);
  }

  // 기존 알림 시간 파싱 (예: "매주 오전 12:00")
  void _parseInitialAlarm() {
    final initial = widget.initialAlarm;
    if (initial == null || initial.isEmpty) return;

    if (initial.contains('오후')) {
      _selectedPeriodIndex = 1;
    } else {
      _selectedPeriodIndex = 0;
    }

    final match = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(initial);
    if (match != null) {
      final h = int.tryParse(match.group(1)!) ?? 12;
      final m = int.tryParse(match.group(2)!) ?? 0;
      final foundIdx = _hours.indexOf(h);
      _selectedHourIndex = foundIdx != -1 ? foundIdx : 0;
      _selectedMinute = m.clamp(0, 59);
    }
  }

  @override
  void dispose() {
    _periodController.dispose();
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  void _submit() {
    final period = _periods[_selectedPeriodIndex];
    final hour = _hours[_selectedHourIndex];
    final minuteStr = _selectedMinute.toString().padLeft(2, '0');
    final formatted = '매주 $period $hour:$minuteStr';

    widget.onSave(formatted);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 290,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // 상단 헤더 (닫기 / 알림 / 완료)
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
                '알림',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF222222),
                ),
              ),
              GestureDetector(
                onTap: _submit,
                child: const Text(
                  '완료',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF0099C3),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // 오전/오후 + 시 + 분 휠 피커
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                // 가운데 선택 영역 회색 하이라이트 박스
                Container(
                  height: 44,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F3F3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                // 3열 스크롤 휠
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 36),
                  child: Row(
                    children: [
                      // 1. 오전 / 오후
                      Expanded(
                        child: CupertinoPicker(
                          scrollController: _periodController,
                          itemExtent: 44,
                          selectionOverlay: const SizedBox.shrink(),
                          onSelectedItemChanged: (index) {
                            setState(() => _selectedPeriodIndex = index);
                          },
                          children: List.generate(_periods.length, (index) {
                            final isSelected = index == _selectedPeriodIndex;
                            return Center(
                              child: Text(
                                _periods[index],
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: isSelected
                                      ? FontWeight.w500
                                      : FontWeight.w400,
                                  color: isSelected
                                      ? const Color(0xFF333333)
                                      : const Color(0xFFBDBDBD),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),

                      // 2. 시 (12, 01 ~ 11)
                      Expanded(
                        child: CupertinoPicker(
                          scrollController: _hourController,
                          itemExtent: 44,
                          looping: true,
                          selectionOverlay: const SizedBox.shrink(),
                          onSelectedItemChanged: (index) {
                            setState(() => _selectedHourIndex = index);
                          },
                          children: List.generate(_hours.length, (index) {
                            final isSelected = index == _selectedHourIndex;
                            return Center(
                              child: Text(
                                _hours[index].toString().padLeft(2, '0'),
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: isSelected
                                      ? FontWeight.w500
                                      : FontWeight.w400,
                                  color: isSelected
                                      ? const Color(0xFF333333)
                                      : const Color(0xFFBDBDBD),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),

                      // 3. 분 (00 ~ 59)
                      Expanded(
                        child: CupertinoPicker(
                          scrollController: _minuteController,
                          itemExtent: 44,
                          looping: true,
                          selectionOverlay: const SizedBox.shrink(),
                          onSelectedItemChanged: (index) {
                            setState(() => _selectedMinute = index);
                          },
                          children: List.generate(60, (index) {
                            final isSelected = index == _selectedMinute;
                            return Center(
                              child: Text(
                                index.toString().padLeft(2, '0'),
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: isSelected
                                      ? FontWeight.w500
                                      : FontWeight.w400,
                                  color: isSelected
                                      ? const Color(0xFF333333)
                                      : const Color(0xFFBDBDBD),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
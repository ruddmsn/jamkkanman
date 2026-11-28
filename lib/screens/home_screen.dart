import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../services/notification_service.dart';
import '../widgets/add_checklist_sheet.dart';
import '../widgets/add_item_sheet.dart';
import '../widgets/alarm_sheet.dart';
import '../widgets/checklist_setting_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List checklists = [];
  bool isLoading = true;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.88);
    _loadChecklists();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationService.requestPermissions();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // DB 데이터 조회
  Future<void> _loadChecklists() async {
    final data = await DbService.fetchChecklists();
    setState(() {
      checklists = data;
      isLoading = false;
    });
  }

  // 특정 체크리스트의 최신 데이터로 알림 예약/갱신 동기화
  Future<void> _syncNotificationById(dynamic checklistId) async {
    final index = checklists.indexWhere(
      (c) => c['id'].toString() == checklistId.toString(),
    );
    if (index != -1) {
      await NotificationService.syncChecklistNotification(
        Map<String, dynamic>.from(checklists[index]),
      );
    }
  }

  // 체크리스트 추가 바텀시트 열기
  void _openAddChecklistSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddChecklistSheet(
        onAdd: (title) async {
          await DbService.insertChecklist(title);
          await _loadChecklists();

          // 새로 추가된 마지막 카드로 부드럽게 이동
          if (checklists.isNotEmpty && _pageController.hasClients) {
            _pageController.animateToPage(
              checklists.length - 1,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        },
      ),
    );
  }

  // 물건 추가 바텀시트 열기
  void _openAddItemSheet(Map<String, dynamic> checklist) {
    final id = checklist['id'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddItemSheet(
        onAdd: (names) async {
          await DbService.insertItems(id, names);
          await _loadChecklists();
          await _syncNotificationById(id);
        },
      ),
    );
  }

  // 알림 설정 바텀시트 열기
  void _openAlarmSheet(Map<String, dynamic> checklist) {
    final id = checklist['id'];
    final currentAlarm = checklist['alarm_time']?.toString();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => AlarmSheet(
        initialAlarm: currentAlarm,
        onSave: (alarmTime) async {
          await DbService.updateAlarmTime(id, alarmTime);
          await _loadChecklists();
          await _syncNotificationById(id);
        },
      ),
    );
  }

  // 체크리스트 설정 바텀시트 열기 (제목 수정 / 삭제)
  void _openSettingSheet(Map<String, dynamic> checklist) {
    final id = checklist['id'];
    final currentTitle = checklist['title']?.toString() ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ChecklistSettingSheet(
        initialTitle: currentTitle,
        onUpdate: (newTitle) async {
          await DbService.updateChecklistTitle(id, newTitle);
          await _loadChecklists();
        },
        onDelete: () async {
          await DbService.deleteChecklist(id);
          await NotificationService.cancelNotification(id);
          await _loadChecklists();

          if (checklists.isNotEmpty && _pageController.hasClients) {
            final currentPage = _pageController.page?.round() ?? 0;
            if (currentPage >= checklists.length) {
              _pageController.jumpToPage(checklists.length - 1);
            }
          }
        },
      ),
    );
  }

  String? _formatAlarmTime(dynamic rawAlarm) {
    if (rawAlarm == null) return null;
    var str = rawAlarm.toString().trim();
    if (str.isEmpty || str.toLowerCase() == 'null') return null;

    if (str.startsWith('오전') || str.startsWith('오후')) {
      return str;
    }

    final parts = str.split(':');
    if (parts.length >= 2) {
      final hour24 = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (hour24 != null && minute != null) {
        final period = hour24 < 12 ? '오전' : '오후';
        final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
        final minuteStr = minute.toString().padLeft(2, '0');
        return '$period $hour12:$minuteStr';
      }
    }

    return str;
  }

  @override
  Widget build(BuildContext context) {
    final hasChecklists = checklists.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.asset('assets/01B7DF.png', width: 64, height: 64),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 62,
                      child: ElevatedButton(
                        onPressed: _openAddChecklistSheet,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0099C3),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(27),
                          ),
                        ),
                        child: Text(
                          hasChecklists ? '추가하기' : '추가하기',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 체크리스트 카드 가로 스크롤 영역
              if (!isLoading && hasChecklists) ...[
                const SizedBox(height: 36),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: checklists.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: _buildChecklistCard(checklists[index]),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // 체크리스트 카드 위젯
  Widget _buildChecklistCard(Map<String, dynamic> checklist) {
    final checklistId = checklist['id'];
    final title = checklist['title']?.toString() ?? '';
    final formattedAlarm = _formatAlarmTime(checklist['alarm_time']);
    final List items = (checklist['items'] as List?) ?? [];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(32, 36, 32, 24),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 체크리스트 제목
          Text(
            title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: Color(0xFF333333),
            ),
          ),
          if (formattedAlarm != null) ...[
            const SizedBox(height: 8),
            Text(
              formattedAlarm,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Color(0xFF9E9E9E),
              ),
            ),
            const SizedBox(height: 28),
          ] else
            const SizedBox(height: 36),

          // 물건 추가하기 버튼
          GestureDetector(
            onTap: () => _openAddItemSheet(checklist),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add, size: 20, color: Color(0xFF666666)),
                SizedBox(width: 8),
                Text(
                  '추가하기',
                  style: TextStyle(fontSize: 15, color: Color(0xFF666666)),
                ),
              ],
            ),
          ),

          // 추가된 물건 목록 표시
          if (items.isNotEmpty) ...[
            const SizedBox(height: 28),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: items.map((item) {
                    final itemId = item['id'];
                    final itemName = item['name']?.toString() ?? '';
                    final isChecked = item['is_checked']?.toString() == '1';

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GestureDetector(
                        onTap: () async {
                          await DbService.updateItemCheck(
                            itemId,
                            isChecked ? 0 : 1,
                          );
                          await _loadChecklists();
                          await _syncNotificationById(checklistId);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isChecked
                                ? const Color(0xFFD9EEF3)
                                : const Color(0xFFECECEC),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                'assets/01B7DF.png',
                                width: 14,
                                height: 14,
                                color: isChecked
                                    ? const Color(0xFF0099C3)
                                    : const Color(0xFFB5B5B5),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                itemName,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: isChecked
                                      ? const Color(0xFF0099C3)
                                      : const Color(0xFF888888),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ] else
            const Spacer(),

          // 하단 알림 / 설정 버튼
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              GestureDetector(
                onTap: () => _openAlarmSheet(checklist),
                child: const Text(
                  '알림',
                  style: TextStyle(fontSize: 15, color: Color(0xFFA9A9A9)),
                ),
              ),
              GestureDetector(
                onTap: () => _openSettingSheet(checklist),
                child: const Text(
                  '설정',
                  style: TextStyle(fontSize: 15, color: Color(0xFFA9A9A9)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
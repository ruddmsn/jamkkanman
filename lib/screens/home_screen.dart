import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../widgets/add_checklist_sheet.dart';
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
          await _loadChecklists();

          // 삭제 후 현재 페이지 인덱스가 범위를 벗어나지 않도록 보정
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
              // 상단 로고 & 추가하기 버튼 (좌우 여백 28 적용)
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
    final title = checklist['title']?.toString() ?? '';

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
          const SizedBox(height: 36),

          // 물건 추가하기 버튼
          GestureDetector(
            onTap: () {
              // 물건 추가 기능 연결
            },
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
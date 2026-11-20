import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../widgets/add_checklist_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List checklists = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadChecklists();
  }

  // DB 데이터 조회
  Future<void> _loadChecklists() async {
    final data = await DbService.fetchChecklists();
    setState(() {
      checklists = data;
      isLoading = false;
    });
  }

  void _openAddChecklistSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddChecklistSheet(
        onAdd: (title) async {
          print('새 체크리스트: $title');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 18, 28, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 상단 로고
              Image.asset(
                'assets/01B7DF.png',
                width: 64,
                height: 64,
              ),
              const SizedBox(height: 20),

              // 추가하기 버튼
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
                  child: const Text(
                    '추가하기',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
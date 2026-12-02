import 'package:flutter/foundation.dart';
import 'package:mysql_client/mysql_client.dart';
import '../db_config.dart';

class DbService {
  static Future<MySQLConnection> connect() async {
    final conn = await MySQLConnection.createConnection(
      host: "10.0.2.2",
      port: 3306,
      userName: "root",
      password: dbPassword,
      databaseName: "jamkkanman",
      secure: false,
    );
    await conn.connect();
    return conn;
  }

  // 목록 조회
  static Future<List> fetchChecklists() async {
    MySQLConnection? conn;
    try {
      conn = await connect();
      final checklistRes = await conn.execute(
        "SELECT id, title, alarm_time FROM checklists",
      );
      final itemRes = await conn.execute(
        "SELECT id, checklist_id, name, is_checked FROM items",
      );

      final allItems = itemRes.rows
          .map((r) => Map<String, dynamic>.from(r.assoc()))
          .toList();

      return checklistRes.rows.map((r) {
        final map = Map<String, dynamic>.from(r.assoc());
        final id = map['id']?.toString();
        map['items'] = allItems
            .where((it) => it['checklist_id']?.toString() == id)
            .toList();
        return map;
      }).toList();
    } catch (e) {
      debugPrint("조회 에러: $e");
      return [];
    } finally {
      await conn?.close();
    }
  }

  // 체크리스트 생성
  static Future<void> insertChecklist(String title) async {
    MySQLConnection? conn;
    try {
      conn = await connect();
      await conn.execute(
        "INSERT INTO checklists (title) VALUES (:title)",
        {"title": title},
      );
    } catch (e) {
      debugPrint("체크리스트 저장 에러: $e");
    } finally {
      await conn?.close();
    }
  }

  // 제목 수정
  static Future<void> updateChecklistTitle(dynamic id, String title) async {
    MySQLConnection? conn;
    try {
      conn = await connect();
      await conn.execute(
        "UPDATE checklists SET title = :title WHERE id = :id",
        {"title": title, "id": id},
      );
    } catch (e) {
      debugPrint("제목 수정 에러: $e");
    } finally {
      await conn?.close();
    }
  }

  // 알림 시간 수정
  static Future<void> updateAlarmTime(dynamic id, String alarmTime) async {
    MySQLConnection? conn;
    try {
      conn = await connect();
      await conn.execute(
        "UPDATE checklists SET alarm_time = :alarmTime WHERE id = :id",
        {"alarmTime": alarmTime, "id": id},
      );
    } catch (e) {
      debugPrint("알림 저장 에러: $e");
    } finally {
      await conn?.close();
    }
  }

  // 체크리스트 삭제
  static Future<void> deleteChecklist(dynamic id) async {
    MySQLConnection? conn;
    try {
      conn = await connect();
      await conn.execute(
        "DELETE FROM checklists WHERE id = :id",
        {"id": id},
      );
    } catch (e) {
      debugPrint("체크리스트 삭제 에러: $e");
    } finally {
      await conn?.close();
    }
  }

  // 물건 추가
  static Future<void> insertItems(
    dynamic checklistId,
    List<String> names,
  ) async {
    MySQLConnection? conn;
    try {
      conn = await connect();
      for (final name in names) {
        await conn.execute(
          "INSERT INTO items (checklist_id, name, is_checked) VALUES (:checklistId, :name, 0)",
          {"checklistId": checklistId, "name": name},
        );
      }
    } catch (e) {
      debugPrint("물건 저장 에러: $e");
    } finally {
      await conn?.close();
    }
  }

  // 체크 상태 변경
  static Future<void> updateItemCheck(dynamic itemId, int isChecked) async {
    MySQLConnection? conn;
    try {
      conn = await connect();
      await conn.execute(
        "UPDATE items SET is_checked = :isChecked WHERE id = :itemId",
        {"isChecked": isChecked, "itemId": itemId},
      );
    } catch (e) {
      debugPrint("체크 상태 변경 에러: $e");
    } finally {
      await conn?.close();
    }
  }
}
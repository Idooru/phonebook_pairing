import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';

class ContactsScreen extends StatefulWidget {
  @override
  _ContactsScreenState createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  List<Contact> contacts = [];
  bool isLoading = false;
  PermissionStatus? permissionStatus;

  @override
  void initState() {
    super.initState();
    _checkPermissionStatus(); // 권한 상태만 확인
  }

  // 1단계: 권한 상태 확인만
  Future<void> _checkPermissionStatus() async {
    final status = await Permission.contacts.status;
    setState(() {
      permissionStatus = status;
    });
  }

  // 2단계: 사용자가 버튼 클릭할 때 권한 요청
  Future<void> _loadContacts() async {
    setState(() => isLoading = true);

    // 아직 요청하지 않았다면 요청
    if (permissionStatus?.isDenied ?? true) {
      final status = await Permission.contacts.request();
      setState(() => permissionStatus = status);
    }

    if (permissionStatus?.isGranted ?? false) {
      final Iterable<Contact> contactList =
          await FlutterContacts.getContacts(withProperties: true);

      setState(() {
        contacts = contactList.toList();
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
      _showPermissionDialog();
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('권한 필요'),
        content: Text('연락처에 접근하려면 권한을 허용해주세요'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('취소'),
          ),
          TextButton(
            onPressed: () {
              openAppSettings(); // 설정 앱 열기
              Navigator.pop(context);
            },
            child: Text('설정'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('연락처')),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : contacts.isEmpty
              ? Center(
                  child: ElevatedButton(
                    onPressed: _loadContacts,
                    child: Text('연락처 불러오기'),
                  ),
                )
              : ListView.builder(
                  itemCount: contacts.length,
                  itemBuilder: (context, index) {
                    Contact contact = contacts[index];
                    return ListTile(
                      title: Text("이름: ${contact.displayName ?? ''}"),
                      subtitle: Text(
                        "전화번호: ${contact.phones.isNotEmpty ? contact.phones.first.number : '번호 없음'}",
                      ),
                    );
                  },
                ),
    );
  }
}

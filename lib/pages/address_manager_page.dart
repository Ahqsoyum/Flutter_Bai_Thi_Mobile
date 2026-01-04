import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:provider/provider.dart';
import 'package:dvhcvn/dvhcvn.dart' as dvhcvn;
import '../providers/auth_provider.dart';
import '../models/address.dart';

class AddressManagerPage extends StatefulWidget {
  const AddressManagerPage({super.key});

  @override
  State<AddressManagerPage> createState() => _AddressManagerPageState();
}

class _AddressManagerPageState extends State<AddressManagerPage> {
  final Color primaryBlue = const Color(0xFF4FACFE);

  // --- HÀM ĐẶT MẶC ĐỊNH ---
  void _setDefault(String addressId) async {
    final userId = context.read<AuthProvider>().user?.id;
    final ref = FirebaseDatabase.instance.ref('addresses/$userId');
    
    final snapshot = await ref.get();
    if (snapshot.exists) {
      Map<dynamic, dynamic> data = snapshot.value as Map;
      for (var id in data.keys) {
        // Chỉ đặt true cho ID được chọn, còn lại là false
        await ref.child(id).update({'isDefault': id == addressId});
      }
    }
  }

  void _showAddressDialog({Address? address}) {
    final nameCtrl = TextEditingController(text: address?.name);
    final phoneCtrl = TextEditingController(text: address?.phone);
    final detailCtrl = TextEditingController(text: address?.detail);
    
    dvhcvn.Level1? selectedCity;
    dvhcvn.Level2? selectedDistrict;
    dvhcvn.Level3? selectedWard;

    // Logic tìm lại địa chỉ cũ để hiển thị dropdown khi Sửa
    if (address != null) {
      try {
        selectedCity = dvhcvn.level1s.firstWhere((e) => e.name == address.city);
        selectedDistrict = selectedCity.children.firstWhere((e) => e.name == address.district);
        selectedWard = selectedDistrict.children.firstWhere((e) => e.name == address.ward);
      } catch (_) {}
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(address == null ? "Thêm địa chỉ mới" : "Chỉnh sửa", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Họ tên", border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: "Số điện thoại", border: OutlineInputBorder())),
                const SizedBox(height: 10),

                DropdownButtonFormField<dvhcvn.Level1>(
                  decoration: const InputDecoration(labelText: "Tỉnh/Thành phố", border: OutlineInputBorder()),
                  value: selectedCity,
                  items: dvhcvn.level1s.map((e) => DropdownMenuItem(value: e, child: Text(e.name))).toList(),
                  onChanged: (val) {
                    setModalState(() {
                      selectedCity = val;
                      selectedDistrict = null;
                      selectedWard = null;
                    });
                  },
                ),
                const SizedBox(height: 10),

                DropdownButtonFormField<dvhcvn.Level2>(
                  decoration: const InputDecoration(labelText: "Quận/Huyện", border: OutlineInputBorder()),
                  value: selectedDistrict,
                  items: selectedCity?.children.map((e) => DropdownMenuItem(value: e, child: Text(e.name))).toList() ?? [],
                  onChanged: (val) {
                    setModalState(() {
                      selectedDistrict = val;
                      selectedWard = null;
                    });
                  },
                ),
                const SizedBox(height: 10),

                DropdownButtonFormField<dvhcvn.Level3>(
                  decoration: const InputDecoration(labelText: "Phường/Xã", border: OutlineInputBorder()),
                  value: selectedWard,
                  items: selectedDistrict?.children.map((e) => DropdownMenuItem(value: e, child: Text(e.name))).toList() ?? [],
                  onChanged: (val) => setModalState(() => selectedWard = val),
                ),
                const SizedBox(height: 10),

                TextField(controller: detailCtrl, decoration: const InputDecoration(labelText: "Số nhà, tên đường", border: OutlineInputBorder())),
                const SizedBox(height: 20),
                
                SizedBox(
                  width: double.infinity, height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: primaryBlue, foregroundColor: Colors.white),
                    onPressed: () async {
                      if (selectedCity == null || selectedDistrict == null || selectedWard == null || nameCtrl.text.isEmpty) return;
                      
                      final userId = context.read<AuthProvider>().user?.id;
                      final ref = FirebaseDatabase.instance.ref('addresses/$userId');
                      
                      // KIỂM TRA XEM ĐÃ CÓ ĐỊA CHỈ NÀO CHƯA
                      final snapshot = await ref.get();
                      bool isFirstAddress = !snapshot.exists;

                      final newAddrData = {
                        'name': nameCtrl.text,
                        'phone': phoneCtrl.text,
                        'city': selectedCity!.name,
                        'district': selectedDistrict!.name,
                        'ward': selectedWard!.name,
                        'detail': detailCtrl.text,
                        // Nếu là địa chỉ đầu tiên thì auto true, nếu sửa thì giữ nguyên
                        'isDefault': address == null ? isFirstAddress : address.isDefault, 
                      };

                      if (address == null) {
                        await ref.push().set(newAddrData);
                      } else {
                        await ref.child(address.id).update(newAddrData);
                      }
                      Navigator.pop(context);
                    },
                    child: const Text("Lưu địa chỉ"),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthProvider>().user?.id;
    final addrRef = FirebaseDatabase.instance.ref('addresses/$userId');

    return Scaffold(
      appBar: AppBar(title: const Text("Địa chỉ giao hàng"), backgroundColor: primaryBlue, foregroundColor: Colors.white),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddressDialog(),
        backgroundColor: primaryBlue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder(
        stream: addrRef.onValue,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) return const Center(child: Text("Chưa có địa chỉ nào."));

          Map<dynamic, dynamic> data = snapshot.data!.snapshot.value as Map;
          List<Address> addresses = data.entries.map((e) => Address.fromMap(e.key, e.value)).toList();

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: addresses.length,
            itemBuilder: (context, index) {
              final addr = addresses[index];
              return Card(
                // Viền xanh nếu là địa chỉ mặc định
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: addr.isDefault ? primaryBlue : Colors.transparent, width: 2),
                ),
                child: ListTile(
                  title: Row(
                    children: [
                      Text(addr.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      if (addr.isDefault)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: Colors.redAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                          child: const Text("Mặc định", style: TextStyle(color: Colors.redAccent, fontSize: 10)),
                        )
                    ],
                  ),
                  subtitle: Text("${addr.phone}\n${addr.detail}, ${addr.ward}, ${addr.district}, ${addr.city}"),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') _showAddressDialog(address: addr);
                      if (value == 'delete') FirebaseDatabase.instance.ref('addresses/$userId/${addr.id}').remove();
                      if (value == 'default') _setDefault(addr.id);
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'edit', child: Text("Sửa")),
                      const PopupMenuItem(value: 'delete', child: Text("Xóa")),
                      if (!addr.isDefault) const PopupMenuItem(value: 'default', child: Text("Đặt làm mặc định")),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
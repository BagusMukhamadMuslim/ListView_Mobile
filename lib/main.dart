import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'item_model.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aplikasi List Item',
      theme: ThemeData(
        primarySwatch: Colors.red,
        scaffoldBackgroundColor: const Color(0xffF5F5F5),
      ),
      home: const ItemListPage(),
    );
  }
}

class ItemListPage extends StatefulWidget {
  const ItemListPage({super.key});

  @override
  State<ItemListPage> createState() => _ItemListPageState();
}

class _ItemListPageState extends State<ItemListPage> {
  final TextEditingController _nameCntrl = TextEditingController();

  final TextEditingController _desCntrl = TextEditingController();

  final TextEditingController _searchCntrl = TextEditingController();

  String _selectedCategory = 'Elektronik';

  String _sortValue = 'Nama';

  Uint8List? _selectedImage;

  String _base64Image = '';

  // DATA DUMMY
  final List<ItemModel> _dummyItems = [
    ItemModel(
      id: 'ITM-1001',
      name: 'Laptop',
      description: 'Laptop Gaming RTX',
      category: 'Elektronik',
      imageBase64: '',
    ),

    ItemModel(
      id: 'ITM-1002',
      name: 'Mouse',
      description: 'Mouse Wireless Gaming',
      category: 'Aksesoris',
      imageBase64: '',
    ),

    ItemModel(
      id: 'ITM-1003',
      name: 'Keyboard',
      description: 'Keyboard Mechanical RGB',
      category: 'Elektronik',
      imageBase64: '',
    ),
  ];

  List<ItemModel> _items = [];

  List<ItemModel> _filteredItems = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // LOAD DATA
  Future<void> _loadData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? itemString = prefs.getString('items_list');

    if (itemString != null) {
      List<dynamic> itemMap = json.decode(itemString);

      setState(() {
        _items = itemMap.map((item) => ItemModel.fromMap(item)).toList();

        _filteredItems = _items;
      });
    } else {
      setState(() {
        _items = List.from(_dummyItems);

        _filteredItems = _items;
      });

      await _saveData();
    }
  }

  // SAVE DATA
  Future<void> _saveData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    List<Map<String, dynamic>> itemMap = _items
        .map((item) => item.toMap())
        .toList();

    String itemString = json.encode(itemMap);

    await prefs.setString('items_list', itemString);
  }

  // GENERATE UNIQUE ID
  String _generateUniqueId() {
    Random random = Random();

    int number = 1000 + random.nextInt(9000);

    return 'ITM-$number';
  }

  // SEARCH ITEM
  void _searchItem(String keyword) {
    List<ItemModel> results = [];

    if (keyword.isEmpty) {
      results = _items;
    } else {
      results = _items.where((item) {
        return item.name.toLowerCase().contains(keyword.toLowerCase()) ||
            item.description.toLowerCase().contains(keyword.toLowerCase()) ||
            item.category.toLowerCase().contains(keyword.toLowerCase()) ||
            item.id.toLowerCase().contains(keyword.toLowerCase());
      }).toList();
    }

    setState(() {
      _filteredItems = results;
    });
  }

  // SORT ITEM
  void _sortItems(String value) {
    setState(() {
      _sortValue = value;

      if (value == 'Nama') {
        _filteredItems.sort((a, b) => a.name.compareTo(b.name));
      } else {
        _filteredItems.sort((a, b) => a.category.compareTo(b.category));
      }
    });
  }

  // PICK IMAGE
  Future<void> _pickImage() async {
    final picker = ImagePicker();

    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();

      setState(() {
        _selectedImage = bytes;

        _base64Image = base64Encode(bytes);
      });
    }
  }

  // ADD ITEM
  Future<void> _addItem() async {
    if (_nameCntrl.text.trim().isEmpty || _desCntrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama dan Deskripsi tidak boleh kosong')),
      );
      return;
    }

    ItemModel newItem = ItemModel(
      id: _generateUniqueId(),
      name: _nameCntrl.text.trim(),
      description: _desCntrl.text.trim(),
      category: _selectedCategory,
      imageBase64: _base64Image,
    );

    setState(() {
      _items.add(newItem);

      _filteredItems = _items;
    });

    await _saveData();

    _nameCntrl.clear();
    _desCntrl.clear();

    _selectedImage = null;
    _base64Image = '';

    if (!mounted) return;

    Navigator.pop(context);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Item berhasil ditambahkan')));
  }

  // DELETE ITEM
  Future<void> _deleteItem(String id) async {
    setState(() {
      _items.removeWhere((item) => item.id == id);

      _filteredItems = _items;
    });

    await _saveData();

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Item berhasil dihapus')));
  }

  // EDIT ITEM
  Future<void> _editItem(ItemModel item) async {
    _nameCntrl.text = item.name;

    _desCntrl.text = item.description;

    _selectedCategory = item.category;

    _base64Image = item.imageBase64;

    _selectedImage = item.imageBase64.isNotEmpty
        ? base64Decode(item.imageBase64)
        : null;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          title: const Text('Edit Item'),

          content: SingleChildScrollView(
            child: Column(
              children: [
                GestureDetector(
                  onTap: _pickImage,

                  child: CircleAvatar(
                    radius: 50,

                    backgroundColor: Colors.redAccent,

                    backgroundImage: _selectedImage != null
                        ? MemoryImage(_selectedImage!)
                        : null,

                    child: _selectedImage == null
                        ? const Icon(Icons.image, color: Colors.white)
                        : null,
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: _nameCntrl,
                  decoration: const InputDecoration(labelText: 'Nama Item'),
                ),

                const SizedBox(height: 10),

                TextField(
                  controller: _desCntrl,
                  decoration: const InputDecoration(labelText: 'Deskripsi'),
                ),

                const SizedBox(height: 15),

                DropdownButtonFormField<String>(
                  value: _selectedCategory,

                  decoration: const InputDecoration(labelText: 'Kategori'),

                  items: ['Elektronik', 'Aksesoris', 'Peralatan']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),

                  onChanged: (value) {
                    setState(() {
                      _selectedCategory = value!;
                    });
                  },
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Batal'),
            ),

            ElevatedButton(
              onPressed: () async {
                int index = _items.indexWhere(
                  (element) => element.id == item.id,
                );

                _items[index] = ItemModel(
                  id: item.id,
                  name: _nameCntrl.text,
                  description: _desCntrl.text,
                  category: _selectedCategory,
                  imageBase64: _base64Image,
                );

                await _saveData();

                setState(() {
                  _filteredItems = _items;
                });

                if (!mounted) return;

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Item berhasil diupdate')),
                );
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );
  }

  // DETAIL ITEM
  void _showItemDetail(ItemModel item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: 60,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),

                const SizedBox(height: 20),

                CircleAvatar(
                  radius: 70,

                  backgroundColor: Colors.redAccent,

                  backgroundImage: item.imageBase64.isNotEmpty
                      ? MemoryImage(base64Decode(item.imageBase64))
                      : null,

                  child: item.imageBase64.isEmpty
                      ? const Icon(Icons.image, size: 50, color: Colors.white)
                      : null,
                ),

                const SizedBox(height: 20),

                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    item.category,
                    style: TextStyle(
                      color: Colors.red.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Deskripsi',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.grey[800],
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    item.description,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    const Icon(Icons.qr_code, color: Colors.red),

                    const SizedBox(width: 10),

                    Text(
                      item.id,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
    );
  }

  // SHOW ADD DIALOG
  void _showAddDialog() {
    _nameCntrl.clear();
    _desCntrl.clear();

    _selectedImage = null;
    _base64Image = '';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          title: const Text('Tambah Item Baru'),

          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: _pickImage,

                  child: CircleAvatar(
                    radius: 50,

                    backgroundColor: Colors.redAccent,

                    backgroundImage: _selectedImage != null
                        ? MemoryImage(_selectedImage!)
                        : null,

                    child: _selectedImage == null
                        ? const Icon(Icons.add_a_photo, color: Colors.white)
                        : null,
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: _nameCntrl,
                  decoration: const InputDecoration(labelText: 'Nama Item'),
                ),

                const SizedBox(height: 10),

                TextField(
                  controller: _desCntrl,
                  decoration: const InputDecoration(labelText: 'Deskripsi'),
                ),

                const SizedBox(height: 15),

                DropdownButtonFormField<String>(
                  value: _selectedCategory,

                  decoration: const InputDecoration(labelText: 'Kategori'),

                  items: ['Elektronik', 'Aksesoris', 'Peralatan']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),

                  onChanged: (value) {
                    setState(() {
                      _selectedCategory = value!;
                    });
                  },
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),

            ElevatedButton(onPressed: _addItem, child: const Text('Simpan')),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _nameCntrl.dispose();
    _desCntrl.dispose();
    _searchCntrl.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,

        backgroundColor: Colors.redAccent,

        centerTitle: true,

        title: const Text(
          'Daftar Item',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: TextField(
              controller: _searchCntrl,

              onChanged: _searchItem,

              decoration: InputDecoration(
                hintText: 'Cari item...',

                prefixIcon: const Icon(Icons.search),

                filled: true,

                fillColor: Colors.white,

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),

                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: DropdownButtonFormField<String>(
              value: _sortValue,

              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),

              items: ['Nama', 'Kategori']
                  .map(
                    (e) =>
                        DropdownMenuItem(value: e, child: Text('Urutkan: $e')),
                  )
                  .toList(),

              onChanged: (value) {
                _sortItems(value!);
              },
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: _filteredItems.isEmpty
                ? const Center(child: Text('Item tidak ditemukan'))
                : ListView.builder(
                    itemCount: _filteredItems.length,

                    itemBuilder: (context, index) {
                      final item = _filteredItems[index];

                      return GestureDetector(
                        onTap: () {
                          _showItemDetail(item);
                        },

                        child: Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),

                          decoration: BoxDecoration(
                            color: Colors.white,

                            borderRadius: BorderRadius.circular(24),

                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),

                                blurRadius: 10,

                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),

                          child: Padding(
                            padding: const EdgeInsets.all(14),

                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 35,

                                  backgroundColor: Colors.redAccent,

                                  backgroundImage: item.imageBase64.isNotEmpty
                                      ? MemoryImage(
                                          base64Decode(item.imageBase64),
                                        )
                                      : null,

                                  child: item.imageBase64.isEmpty
                                      ? Text(
                                          item.id.substring(4),

                                          style: const TextStyle(
                                            color: Colors.white,

                                            fontWeight: FontWeight.bold,
                                          ),
                                        )
                                      : null,
                                ),

                                const SizedBox(width: 15),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,

                                    children: [
                                      Text(
                                        item.name,

                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,

                                          fontSize: 19,
                                        ),
                                      ),

                                      const SizedBox(height: 6),

                                      Text(
                                        item.description,

                                        maxLines: 2,

                                        overflow: TextOverflow.ellipsis,

                                        style: TextStyle(
                                          color: Colors.grey[700],
                                        ),
                                      ),

                                      const SizedBox(height: 10),

                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,

                                          vertical: 5,
                                        ),

                                        decoration: BoxDecoration(
                                          color: Colors.red.shade50,

                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),

                                        child: Text(
                                          item.category,

                                          style: TextStyle(
                                            color: Colors.red.shade700,

                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Column(
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit,

                                        color: Colors.blue,
                                      ),

                                      onPressed: () {
                                        _editItem(item);
                                      },
                                    ),

                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,

                                        color: Colors.red,
                                      ),

                                      onPressed: () async {
                                        bool? confirm = await showDialog(
                                          context: context,

                                          builder: (context) {
                                            return AlertDialog(
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),

                                              title: const Text('Konfirmasi'),

                                              content: const Text(
                                                'Yakin ingin menghapus item ini?',
                                              ),

                                              actions: [
                                                TextButton(
                                                  onPressed: () {
                                                    Navigator.pop(
                                                      context,
                                                      false,
                                                    );
                                                  },

                                                  child: const Text('Batal'),
                                                ),

                                                ElevatedButton(
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                        backgroundColor:
                                                            Colors.red,
                                                      ),

                                                  onPressed: () {
                                                    Navigator.pop(
                                                      context,
                                                      true,
                                                    );
                                                  },

                                                  child: const Text('Hapus'),
                                                ),
                                              ],
                                            );
                                          },
                                        );

                                        if (confirm == true) {
                                          _deleteItem(item.id);
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.redAccent,

        onPressed: _showAddDialog,

        icon: const Icon(Icons.add),

        label: const Text('Tambah'),
      ),
    );
  }
}

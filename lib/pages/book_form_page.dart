import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/book_cubit.dart';
import '../cubits/book_state.dart';
import '../models/book.dart';
import '../models/upload_file.dart';
import '../utils/helpers.dart';
import '../widgets/app_text_field.dart';
import '../widgets/gradient_button.dart';

class BookFormPage extends StatefulWidget {
  final Book? book;

  const BookFormPage({super.key, this.book});

  @override
  State<BookFormPage> createState() => _BookFormPageState();
}

class _BookFormPageState extends State<BookFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulCtrl;
  late final TextEditingController _penulisCtrl;
  late final TextEditingController _penerbitCtrl;
  late final TextEditingController _tahunCtrl;
  late final TextEditingController _stokCtrl;

  UploadFile? _newCover;
  bool _removeOldCover = false;

  bool get _isEdit => widget.book != null;
  bool get _showOldCover =>
      _isEdit &&
      widget.book!.coverUrl != null &&
      widget.book!.coverUrl!.isNotEmpty &&
      !_removeOldCover &&
      _newCover == null;

  @override
  void initState() {
    super.initState();
    _judulCtrl = TextEditingController(text: widget.book?.judul ?? '');
    _penulisCtrl = TextEditingController(text: widget.book?.penulis ?? '');
    _penerbitCtrl = TextEditingController(text: widget.book?.penerbit ?? '');
    _tahunCtrl = TextEditingController(
      text: widget.book != null ? '${widget.book!.tahunTerbit}' : '',
    );
    _stokCtrl = TextEditingController(
      text: widget.book != null ? '${widget.book!.stok}' : '',
    );
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _penulisCtrl.dispose();
    _penerbitCtrl.dispose();
    _tahunCtrl.dispose();
    _stokCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickCover() async {
    final files = await FilePicker.pickFiles(type: FileType.any);
    if (files.isEmpty) return;

    final picked = files.first;
    final bytes = await picked.xFile.readAsBytes();

    if (bytes.length > maxCoverSize) {
      showMessage('Ukuran sampul maksimal 2 MB', isError: true);
      return;
    }

    if (!isValidCoverExtension(picked.name)) {
      showMessage('Format sampul harus jpg, jpeg, atau png', isError: true);
      return;
    }

    setState(() {
      _newCover = UploadFile(name: picked.name, bytes: bytes);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final bookCubit = context.read<BookCubit>();
    final bool success;

    if (_isEdit) {
      success = await bookCubit.updateBook(
        id: widget.book!.id,
        judul: _judulCtrl.text.trim(),
        penulis: _penulisCtrl.text.trim(),
        penerbit: _penerbitCtrl.text.trim(),
        tahunTerbit: _tahunCtrl.text.trim(),
        stok: _stokCtrl.text.trim(),
        cover: _newCover,
        removeCover: _removeOldCover && _newCover == null,
      );
    } else {
      success = await bookCubit.createBook(
        judul: _judulCtrl.text.trim(),
        penulis: _penulisCtrl.text.trim(),
        penerbit: _penerbitCtrl.text.trim(),
        tahunTerbit: _tahunCtrl.text.trim(),
        stok: _stokCtrl.text.trim(),
        cover: _newCover,
      );
    }

    if (success && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final hasCover = _newCover != null || _showOldCover;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Ubah Buku' : 'Tambah Buku Baru'),
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.mainGradient),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    AppTextField(
                      controller: _judulCtrl,
                      label: 'Judul Buku',
                      icon: Icons.book_rounded,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Judul wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _penulisCtrl,
                      label: 'Penulis',
                      icon: Icons.person_rounded,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Penulis wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _penerbitCtrl,
                      label: 'Penerbit',
                      icon: Icons.business_rounded,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Penerbit wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _tahunCtrl,
                      label: 'Tahun Terbit',
                      icon: Icons.calendar_today_rounded,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Tahun wajib diisi';
                        }
                        if (int.tryParse(v) == null) {
                          return 'Tahun harus angka';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _stokCtrl,
                      label: 'Stok',
                      icon: Icons.inventory_2_rounded,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Stok wajib diisi';
                        }
                        if (int.tryParse(v) == null) {
                          return 'Stok harus angka';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Kartu Sampul Buku
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Sampul Buku (opsional)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_newCover != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.memory(
                          _newCover!.bytes,
                          height: 180,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${_newCover!.name} (${_newCover!.sizeText})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.danger,
                            ),
                            onPressed: () => setState(() => _newCover = null),
                          ),
                        ],
                      ),
                    ] else if (_showOldCover) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          widget.book!.imageUrl!,
                          height: 180,
                          fit: BoxFit.cover,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => setState(() => _removeOldCover = true),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: AppColors.danger,
                        ),
                        label: const Text(
                          'Hapus Sampul Saat Ini',
                          style: TextStyle(color: AppColors.danger),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _pickCover,
                      icon: const Icon(Icons.image_outlined),
                      label: Text(hasCover ? 'Ganti Sampul' : 'Pilih Sampul'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Format: JPG, JPEG, PNG • Maksimal 2 MB',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              BlocBuilder<BookCubit, BookState>(
                builder: (context, state) {
                  return GradientButton(
                    text: _isEdit ? 'Simpan Perubahan' : 'Simpan Buku',
                    icon: Icons.save_rounded,
                    isLoading: state.isSaving,
                    onPressed: _save,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
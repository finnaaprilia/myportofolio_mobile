import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();

  String _experienceName = "";
  String _description = "";
  String _category = "part-time"; // default
  String _thumbnail = "";
  DateTime? _startedAt;
  DateTime? _endedAt;
  final TextEditingController _startedAtController = TextEditingController();
  final TextEditingController _endedAtController = TextEditingController();

  final Map<String, String> _categories = {
    'internship': 'Internship',
    'research': 'Research',
    'volunteer': 'Volunteer',
    'part-time': 'Part-Time',
    'full-time': 'Full-Time',
    'freelance': 'Freelance',
  };

  bool _isSubmitting = false;

  bool _isValidUrl(String value) {
    final uri = Uri.tryParse(value);

    return uri != null &&
        uri.hasScheme &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    _formKey.currentState!.save();

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Pastikan pengguna sudah login.
      final loggedIn = await ensureLoggedIn(context);

      if (!mounted || !loggedIn) return;

      // Ambil token autentikasi.
      final authState = context.read<AuthState>();
      final token = authState.token;

      if (token == null) {
        throw Exception('Token autentikasi tidak ditemukan.');
      }

      // Buat objek Experience sesuai model.
      final experience = Experience(
        title: _experienceName,
        description: _description,
        category: _category,
        thumbnail: _thumbnail,
        startedAt: _startedAt,
        endedAt: _endedAt,
      );

      // Kirim data ke Django REST Framework.
      await context.read<ApiClient>().createExperience(
        experience,
        token: token,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Experience berhasil ditambahkan!')),
      );

      Navigator.pop(context);
    } on ApiException catch (e) {
      if (!mounted) return;

      if (e.statusCode == 401) {
        // Token tidak valid atau sudah kedaluwarsa.
        await context.read<AuthState>().logout();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesi login berakhir. Silakan login kembali.'),
          ),
        );

        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menambahkan pengalaman. '
            'Status code: ${e.statusCode}',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  // dispose _startedAtController dan _endedAtController saat halaman ditutup
  @override
  void dispose() {
    _startedAtController.dispose();
    _endedAtController.dispose();
    super.dispose();
  }

  // Fungsi reusable agar tidak menulis ulang kode showDatePicker 2 kali
  Future<void> _selectDate(
    TextEditingController controller,
    void Function(DateTime) onPicked,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2007),
      lastDate: DateTime(2045),
    );

    if (picked == null) return;

    setState(() {
      onPicked(DateTime.utc(picked.year, picked.month, picked.day));
      final day = picked.day.toString().padLeft(2, '0');
      final month = picked.month.toString().padLeft(2, '0');
      controller.text = '$day/$month/${picked.year}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Center(child: Text('Add Experience Form')),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Experience Name',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                decoration: const InputDecoration(
                  hintText: 'Enter project name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Experience name cannot be empty.';
                  }
                  return null;
                },
                onSaved: (value) {
                  _experienceName = value!.trim();
                },
              ),

              const SizedBox(height: 16),

              const Text(
                'Description',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                maxLines: 5,
                decoration: const InputDecoration(
                  hintText: 'Describe your experience',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Description cannot be empty.';
                  }
                  return null;
                },
                onSaved: (value) {
                  _description = value!.trim();
                },
              ),

              const SizedBox(height: 16),

              const Text(
                'Category',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(border: OutlineInputBorder()),
                initialValue: _category,
                items: _categories.entries
                    .map(
                      (e) =>
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                    )
                    .toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _category = newValue;
                    });
                  }
                },
              ),

              const SizedBox(height: 16),

              const Text(
                'Started At',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _startedAtController,
                readOnly: true,
                onTap: () =>
                    _selectDate(_startedAtController, (d) => _startedAt = d),
                decoration: const InputDecoration(
                  hintText: 'Pilih Tanggal',
                  suffixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (_startedAt == null) {
                    return 'Started At cannot be empty';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              const Text(
                'Ended At (Optional)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _endedAtController,
                readOnly: true,
                onTap: () =>
                    _selectDate(_endedAtController, (d) => _endedAt = d),
                decoration: InputDecoration(
                  hintText: 'Kosongkan jika masih berjalan',
                  border: const OutlineInputBorder(),
                  suffixIcon: _endedAt == null
                      ? const Icon(Icons.calendar_today)
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(() {
                            _endedAt = null;
                            _endedAtController.clear();
                          }),
                        ),
                ),
                validator: (value) {
                  if (_endedAt != null &&
                      _startedAt != null &&
                      _endedAt!.isBefore(_startedAt!)) {
                    return 'Ended At cannot be before Started At.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              const Text(
                'Experience Thumbnail (Optional)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextFormField(
                decoration: const InputDecoration(
                  hintText: 'https://example.com/image.png',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return null;
                  }

                  if (!_isValidUrl(value.trim())) {
                    return 'Please enter a valid HTTP or HTTPS URL.';
                  }

                  return null;
                },
                onSaved: (value) {
                  _thumbnail = value?.trim() ?? '';
                },
              ),

              const SizedBox(height: 24),

              Center(
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const CircularProgressIndicator()
                      : const Text('Save'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

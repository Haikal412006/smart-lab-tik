import 'package:flutter/material.dart';
import '../api_service.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _pw = TextEditingController();
  UserRole _role = UserRole.mahasiswa;
  bool _hide = true, _busy = false;
  String? _error;

  @override
  void dispose() {
    _id.dispose();
    _pw.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await AppScope.of(context).login(_id.text, _pw.text, _role);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.message;
      });
    }
  }

  Future<void> _serverDialog() async {
    final api = AppScope.of(context).api;
    final c = TextEditingController(text: api.baseUrl);
    final messenger = ScaffoldMessenger.of(context);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Alamat server'),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(hintText: 'https://smartlab.example.com'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await api.setBaseUrl(c.text);
              final ok = await api.ping();
              messenger.showSnackBar(SnackBar(
                  content: Text(ok ? 'Terhubung ke server.' : 'Server tidak dapat dijangkau.')));
            },
            child: const Text('Simpan & uji'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        Positioned.fill(child: Image.asset('assets/images/gedung_tik.jpg', fit: BoxFit.cover)),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.purpleDark.withOpacity(.55),
                  AppColors.purple.withOpacity(.88),
                  AppColors.purpleDark,
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.asset('assets/images/logo.png', width: 96, height: 96),
                  ),
                  const SizedBox(height: 16),
                  const Text('SMART LAB TIK',
                      style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                  const SizedBox(height: 6),
                  const Text('Monitoring ketersediaan laboratorium\nGedung TIK secara real-time',
                      textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, height: 1.4)),
                  const SizedBox(height: 26),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 30, offset: Offset(0, 12))],
                    ),
                    child: Form(
                      key: _form,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Masuk',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.ink)),
                        const SizedBox(height: 4),
                        const Text('Gunakan akun kampus Anda.', style: TextStyle(color: AppColors.muted)),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<UserRole>(
                            showSelectedIcon: false,
                            segments: [for (final r in UserRole.values) ButtonSegment(value: r, label: Text(r.label))],
                            selected: {_role},
                            onSelectionChanged: (s) => setState(() => _role = s.first),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _id,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: _role.idLabel,
                            prefixIcon: const Icon(Icons.badge_outlined),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty) ? '${_role.idLabel} wajib diisi' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _pw,
                          obscureText: _hide,
                          onFieldSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            labelText: 'Kata sandi',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              icon: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                              onPressed: () => setState(() => _hide = !_hide),
                            ),
                          ),
                          validator: (v) => (v == null || v.isEmpty) ? 'Kata sandi wajib diisi' : null,
                        ),
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(_error!, style: const TextStyle(color: AppColors.busy, fontWeight: FontWeight.w600)),
                          ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Hubungi admin jurusan untuk mengatur ulang kata sandi.')),
                            ),
                            child: const Text('Lupa kata sandi?'),
                          ),
                        ),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _busy ? null : _submit,
                            child: _busy
                                ? const SizedBox(
                                    width: 22, height: 22,
                                    child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                                : const Text('Masuk'),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Center(
                          child: TextButton.icon(
                            onPressed: _serverDialog,
                            icon: const Icon(Icons.dns_rounded, size: 16),
                            label: const Text('Pengaturan server', style: TextStyle(fontSize: 12)),
                          ),
                        ),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset('assets/images/logo_tik.png', width: 40, height: 40),
                    ),
                    const SizedBox(width: 10),
                    const Flexible(
                      child: Text('Jurusan Teknologi Informasi dan Komputer\nPoliteknik Negeri Lhokseumawe',
                          style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.4)),
                    ),
                  ]),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

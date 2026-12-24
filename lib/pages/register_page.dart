import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/auth_controller.dart';
import '../services/wilayah_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';
import '../widgets/map_pin_picker_dialog.dart';
import '../widgets/wilayah_dropdown_field.dart';
import 'dashboard_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nameC = TextEditingController();
  final emailC = TextEditingController();
  final passC = TextEditingController();
  final confirmPassC = TextEditingController();
  final phoneC = TextEditingController();
  final lokasiC = TextEditingController();
  final alamatC = TextEditingController();
  final pinC = TextEditingController();
  final merchantCodeC = TextEditingController();

  final nameFocus = FocusNode();
  final emailFocus = FocusNode();
  final passFocus = FocusNode();
  final confirmPassFocus = FocusNode();
  final phoneFocus = FocusNode();
  final alamatFocus = FocusNode();
  final pinFocus = FocusNode();

  // Data Wilayah Bertingkat (Cascading Filtered Dropdowns)
  List<WilayahItem> _provinces = [];
  List<WilayahItem> _regencies = [];
  List<WilayahItem> _districts = [];
  List<WilayahItem> _villages = [];

  WilayahItem? _selectedProvince;
  WilayahItem? _selectedRegency;
  WilayahItem? _selectedDistrict;
  WilayahItem? _selectedVillage;

  bool _loadingProvinces = false;
  bool _loadingRegencies = false;
  bool _loadingDistricts = false;
  bool _loadingVillages = false;

  // Error Handling State
  String? nameError;
  String? emailError;
  String? passError;
  String? confirmPassError;
  String? phoneError;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isRegistering = false;

  String _role = 'user';
  String _pinLabel = 'Belum dipilih';

  @override
  void initState() {
    super.initState();
    _loadProvinces();
  }

  @override
  void dispose() {
    nameC.dispose();
    emailC.dispose();
    passC.dispose();
    confirmPassC.dispose();
    phoneC.dispose();
    lokasiC.dispose();
    alamatC.dispose();
    pinC.dispose();
    merchantCodeC.dispose();

    nameFocus.dispose();
    emailFocus.dispose();
    passFocus.dispose();
    confirmPassFocus.dispose();
    phoneFocus.dispose();
    alamatFocus.dispose();
    pinFocus.dispose();
    super.dispose();
  }

  // 1. Muat Provinsi
  Future<void> _loadProvinces() async {
    setState(() => _loadingProvinces = true);
    final items = await WilayahService.getProvinces().catchError((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data wilayah gagal dimuat. Coba lagi.')),
        );
      }
      return <WilayahItem>[];
    });
    if (mounted) {
      setState(() {
        _provinces = items;
        _loadingProvinces = false;
      });
    }
  }

  // 2. Event Ganti Provinsi -> Filter Kota/Kabupaten
  void _onProvinceChanged(WilayahItem? province) async {
    if (province == null || province == _selectedProvince) return;
    setState(() {
      _selectedProvince = province;
      _selectedRegency = null;
      _selectedDistrict = null;
      _selectedVillage = null;
      _regencies = [];
      _districts = [];
      _villages = [];
      _loadingRegencies = true;
    });

    final regencies = await WilayahService.getRegencies(province.id).catchError((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data wilayah gagal dimuat. Coba lagi.')),
        );
      }
      return <WilayahItem>[];
    });
    if (mounted) {
      setState(() {
        _regencies = regencies;
        _loadingRegencies = false;
      });
    }
    _syncLokasiSummary();
  }

  // 3. Event Ganti Kota/Kabupaten -> Filter Kecamatan
  void _onRegencyChanged(WilayahItem? regency) async {
    if (regency == null || regency == _selectedRegency) return;
    setState(() {
      _selectedRegency = regency;
      _selectedDistrict = null;
      _selectedVillage = null;
      _districts = [];
      _villages = [];
      _loadingDistricts = true;
    });

    final districts = await WilayahService.getDistricts(regency.id).catchError((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data wilayah gagal dimuat. Coba lagi.')),
        );
      }
      return <WilayahItem>[];
    });
    if (mounted) {
      setState(() {
        _districts = districts;
        _loadingDistricts = false;
      });
    }
    _syncLokasiSummary();
  }

  // 4. Event Ganti Kecamatan -> Filter Desa/Kelurahan
  void _onDistrictChanged(WilayahItem? district) async {
    if (district == null || district == _selectedDistrict) return;
    setState(() {
      _selectedDistrict = district;
      _selectedVillage = null;
      _villages = [];
      _loadingVillages = true;
    });

    final villages = await WilayahService.getVillages(district.id).catchError((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data wilayah gagal dimuat. Coba lagi.')),
        );
      }
      return <WilayahItem>[];
    });
    if (mounted) {
      setState(() {
        _villages = villages;
        _loadingVillages = false;
      });
    }
    _syncLokasiSummary();
  }

  // 5. Event Ganti Desa/Kelurahan
  void _onVillageChanged(WilayahItem? village) {
    if (village == null) return;
    setState(() {
      _selectedVillage = village;
    });
    _syncLokasiSummary();
  }

  void _syncLokasiSummary() {
    final parts = [
      if (_selectedVillage != null) _selectedVillage!.formattedName,
      if (_selectedDistrict != null) _selectedDistrict!.formattedName,
      if (_selectedRegency != null) _selectedRegency!.formattedName,
      if (_selectedProvince != null) _selectedProvince!.formattedName,
    ];
    if (parts.isNotEmpty) {
      lokasiC.text = parts.join(', ');
    }
  }

  Future<void> _bukaPetaPin() async {
    final result = await MapPinPickerDialog.show(
      context,
      initialCoordinates: pinC.text.trim(),
    );

    if (result != null) {
      setState(() {
        pinC.text = result.coordinates;
        _pinLabel = result.label;

        // Jika alamat masih kosong, isi dengan saran dari pin
        if (alamatC.text.trim().isEmpty) {
          alamatC.text = result.alamatSaran;
        }
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pin lokasi berhasil dipilih: ${result.coordinates}',
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }
  }

  String? _validateName(String val) {
    final trimmed = val.trim();
    if (trimmed.isEmpty) {
      return 'Nama lengkap tidak boleh kosong';
    }
    if (trimmed.length < 3) {
      return 'Nama terlalu pendek (minimal 3 karakter)';
    }
    if (trimmed.length > 50) {
      return 'Nama maksimal 50 karakter';
    }
    final nameRegex = RegExp(r'^[a-zA-Z\s]+$');
    if (!nameRegex.hasMatch(trimmed)) {
      return 'Nama harus berupa string huruf saja (tidak boleh ada angka atau simbol)';
    }
    return null;
  }

  String? _validateEmail(String val) {
    final trimmed = val.trim();
    if (trimmed.isEmpty) {
      return 'Email tidak boleh kosong';
    }
    if (!trimmed.contains('@')) {
      return "Email harus mengandung karakter '@' (contoh: user@gmail.com)";
    }
    final emailRegex = RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,}$');
    if (!emailRegex.hasMatch(trimmed)) {
      return 'Format domain email tidak valid (contoh: user@gmail.com)';
    }
    return null;
  }

  String? _validatePassword(String val) {
    if (val.isEmpty) {
      return 'Password tidak boleh kosong';
    }
    if (val.length < 6) {
      return 'Password minimal 6 karakter';
    }
    if (val.length > 20) {
      return 'Password maksimal 20 karakter';
    }
    if (!RegExp(r'[A-Z]').hasMatch(val)) {
      return 'Password harus ada minimal 1 huruf besar (A-Z)';
    }
    if (!RegExp(r'[a-z]').hasMatch(val)) {
      return 'Password harus ada minimal 1 huruf kecil (a-z)';
    }
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>~_\-+=\[\]\\\/]').hasMatch(val)) {
      return 'Password harus ada minimal 1 simbol (!@#\$%^&* dll)';
    }
    return null;
  }

  String? _validatePhone(String val) {
    final trimmed = val.trim();
    if (trimmed.isEmpty) {
      return 'Nomor HP tidak boleh kosong';
    }
    if (!trimmed.startsWith('62')) {
      return 'Nomor HP harus berawalan 62 (contoh: 628123456789)';
    }
    if (trimmed.length < 11) {
      return 'Nomor HP minimal 11 digit (termasuk kode 62)';
    }
    if (trimmed.length > 14) {
      return 'Nomor HP maksimal 14 digit';
    }
    if (!RegExp(r'^[0-9]+$').hasMatch(trimmed)) {
      return 'Nomor HP hanya boleh berisi angka';
    }
    return null;
  }

  String? _validateConfirmPassword(String val) {
    if (val.isEmpty) {
      return 'Konfirmasi password tidak boleh kosong';
    }
    if (val != passC.text) {
      return 'Konfirmasi password tidak cocok dengan password';
    }
    return null;
  }

  Future<void> _register() async {
    final name = nameC.text.trim();
    final email = emailC.text.trim();
    final pass = passC.text;
    final confirmPass = confirmPassC.text;
    final phone = phoneC.text.trim();
    final alamat = alamatC.text.trim();
    final pin = pinC.text.trim();

    final nErr = _validateName(name);
    final eErr = _validateEmail(email);
    final pErr = _validatePassword(pass);
    final cpErr = _validateConfirmPassword(confirmPass);
    final phErr = _validatePhone(phone);

    setState(() {
      nameError = nErr;
      emailError = eErr;
      passError = pErr;
      confirmPassError = cpErr;
      phoneError = phErr;
    });

    if (nErr != null) {
      nameFocus.requestFocus();
      return;
    }

    if (eErr != null) {
      emailFocus.requestFocus();
      return;
    }

    if (pErr != null) {
      passFocus.requestFocus();
      return;
    }

    if (cpErr != null) {
      confirmPassFocus.requestFocus();
      return;
    }

    if (phErr != null) {
      phoneFocus.requestFocus();
      return;
    }

    if (_selectedProvince == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih Provinsi terlebih dahulu!')),
      );
      return;
    }

    if (_selectedRegency == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih Kota / Kabupaten!')),
      );
      return;
    }

    if (_selectedDistrict == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih Kecamatan!')),
      );
      return;
    }

    if (_selectedVillage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih Desa / Kelurahan!')),
      );
      return;
    }

    if (alamat.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alamat lengkap harus diisi!')),
      );
      alamatFocus.requestFocus();
      return;
    }

    if (pin.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih pin lokasi di peta terlebih dahulu')),
      );
      return;
    }

    final pinFinal = pin;
    final lokasiRingkas = lokasiC.text.trim().isNotEmpty
        ? lokasiC.text.trim()
        : '${_selectedVillage!.formattedName}, ${_selectedDistrict!.formattedName}, ${_selectedRegency!.formattedName}, ${_selectedProvince!.formattedName}';

    setState(() => _isRegistering = true);

    final err = await AuthController.instance.register(
      name,
      email,
      pass,
      _role,
      merchantCode: _role == 'merchant' ? merchantCodeC.text.trim() : null,
      noHp: phone,
      alamat: alamat,
      lokasi: lokasiRingkas,
      pinLokasiMaps: pinFinal,
      provinsi: _selectedProvince!.formattedName,
      kota: _selectedRegency!.formattedName,
      kecamatan: _selectedDistrict!.formattedName,
      desa: _selectedVillage!.formattedName,
    );

    if (!mounted) return;
    setState(() => _isRegistering = false);

    if (err != null) {
      if (err.toLowerCase().contains('email')) {
        setState(() {
          emailError = err;
        });
        emailFocus.requestFocus();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      }
    } else {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DashboardPage()),
        (_) => false,
      );
    }
  }

  InputDecoration _inputDecoration({
    required String labelText,
    String? hintText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? errorText,
    String? helperText,
    String? counterText,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      errorText: errorText,
      helperText: helperText,
      counterText: counterText,
      helperMaxLines: 2,
      errorMaxLines: 2,
      helperStyle: AppFonts.body(color: AppColors.teksAbu, size: 11),
      errorStyle: AppFonts.body(color: AppColors.merah, size: 12),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.merah, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.merah, width: 2),
      ),
      labelStyle: AppFonts.body(color: AppColors.teksAbu, size: 14),
      hintStyle: AppFonts.body(
        color: AppColors.teksAbu.withValues(alpha: 0.7),
        size: 13,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 2,
        ),
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Daftar Akun'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Daftar Akun', style: AppFonts.heading(size: 26)),
              const SizedBox(height: 4),
              Text(
                'Lengkapi data diri dan pilih area wilayah tempat tinggal Anda',
                style: AppFonts.body(color: AppColors.teksAbu, size: 13),
              ),
              const SizedBox(height: 20),

              // Bagian 1: Data Utama Akun
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Informasi Akun',
                      style: AppFonts.heading(size: 14, color: AppColors.primary),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'user', label: Text('Pelanggan')),
                        ButtonSegment(value: 'merchant', label: Text('Mitra')),
                      ],
                      selected: {_role},
                      onSelectionChanged: (nilai) => setState(() => _role = nilai.first),
                    ),
                    const SizedBox(height: 12),
                    if (_role == 'merchant') ...[
                      TextField(
                        controller: merchantCodeC,
                        decoration: const InputDecoration(labelText: 'Kode pendaftaran mitra'),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      controller: nameC,
                      focusNode: nameFocus,
                      maxLength: 50,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                      ],
                      onTap: () {
                        nameFocus.requestFocus();
                        SystemChannels.textInput.invokeMethod('TextInput.show');
                      },
                      onChanged: (val) {
                        setState(() {
                          nameError = val.isEmpty ? null : _validateName(val);
                        });
                      },
                      onTapOutside: (_) => FocusScope.of(context).unfocus(),
                      style: AppFonts.body(),
                      decoration: _inputDecoration(
                        labelText: 'Nama Lengkap',
                        hintText: 'Nama lengkap Anda',
                        prefixIcon: const Icon(Icons.person_outline, size: 20),
                        counterText: '',
                        errorText: nameError,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: emailC,
                      focusNode: emailFocus,
                      keyboardType: TextInputType.emailAddress,
                      onTap: () {
                        emailFocus.requestFocus();
                        SystemChannels.textInput.invokeMethod('TextInput.show');
                      },
                      onChanged: (val) {
                        setState(() {
                          if (val.isEmpty) {
                            emailError = null;
                          } else if (!val.contains('@')) {
                            emailError = "Email harus mengandung karakter '@'";
                          } else {
                            emailError = _validateEmail(val);
                          }
                        });
                      },
                      onTapOutside: (_) => FocusScope.of(context).unfocus(),
                      style: AppFonts.body(),
                      decoration: _inputDecoration(
                        labelText: 'Email',
                        hintText: 'contoh@email.com',
                        prefixIcon: const Icon(Icons.email_outlined, size: 20),
                        errorText: emailError,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: passC,
                      focusNode: passFocus,
                      maxLength: 20,
                      obscureText: _obscurePassword,
                      onTap: () {
                        passFocus.requestFocus();
                        SystemChannels.textInput.invokeMethod('TextInput.show');
                      },
                      onChanged: (val) {
                        setState(() {
                          passError = val.isEmpty ? null : _validatePassword(val);
                          if (confirmPassC.text.isNotEmpty) {
                            confirmPassError = _validateConfirmPassword(confirmPassC.text);
                          }
                        });
                      },
                      onTapOutside: (_) => FocusScope.of(context).unfocus(),
                      style: AppFonts.body(),
                      decoration: _inputDecoration(
                        labelText: 'Password',
                        hintText: 'Masukkan kata sandi',
                        prefixIcon: const Icon(Icons.lock_outline, size: 20),
                        counterText: '',
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20,
                            color: AppColors.teksAbu,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        errorText: passError,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: confirmPassC,
                      focusNode: confirmPassFocus,
                      maxLength: 20,
                      obscureText: _obscureConfirmPassword,
                      onTap: () {
                        confirmPassFocus.requestFocus();
                        SystemChannels.textInput.invokeMethod('TextInput.show');
                      },
                      onChanged: (val) {
                        setState(() {
                          confirmPassError = val.isEmpty
                              ? null
                              : _validateConfirmPassword(val);
                        });
                      },
                      onTapOutside: (_) => FocusScope.of(context).unfocus(),
                      style: AppFonts.body(),
                      decoration: _inputDecoration(
                        labelText: 'Konfirmasi Password',
                        hintText: 'Ketik ulang password',
                        prefixIcon: const Icon(Icons.lock_reset_outlined, size: 20),
                        counterText: '',
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20,
                            color: AppColors.teksAbu,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscureConfirmPassword = !_obscureConfirmPassword;
                            });
                          },
                        ),
                        errorText: confirmPassError,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: phoneC,
                      focusNode: phoneFocus,
                      maxLength: 14,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      onTap: () {
                        phoneFocus.requestFocus();
                        SystemChannels.textInput.invokeMethod('TextInput.show');
                      },
                      onChanged: (val) {
                        setState(() {
                          phoneError = val.isEmpty ? null : _validatePhone(val);
                        });
                      },
                      onTapOutside: (_) => FocusScope.of(context).unfocus(),
                      style: AppFonts.body(),
                      decoration: _inputDecoration(
                        labelText: 'Nomor HP',
                        hintText: 'Contoh: 628123456789',
                        prefixIcon: const Icon(Icons.phone_outlined, size: 20),
                        counterText: '',
                        errorText: phoneError,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Bagian 2: Dropdown Bertingkat Per Area (Provinsi, Kota/Kab, Kecamatan, Desa)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.location_on_rounded,
                            color: AppColors.primary,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Pilih Area & Wilayah',
                          style: AppFonts.heading(size: 14, color: AppColors.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pilihan wilayah otomatis terfilter berurutan dari Provinsi ke Desa',
                      style: AppFonts.body(size: 12, color: AppColors.teksAbu),
                    ),
                    const SizedBox(height: 16),

                    // 1. Pilih Provinsi
                    WilayahDropdownField(
                      label: 'Provinsi',
                      hint: 'Pilih Provinsi...',
                      icon: Icons.map_outlined,
                      selectedItem: _selectedProvince,
                      isEnabled: true,
                      isLoading: _loadingProvinces,
                      items: _provinces,
                      disabledMessage: 'Sedang memuat data provinsi...',
                      onChanged: _onProvinceChanged,
                    ),

                    // 2. Pilih Kota / Kabupaten (Filtered by Province)
                    WilayahDropdownField(
                      label: 'Kota / Kabupaten',
                      hint: _selectedProvince == null
                          ? 'Pilih provinsi terlebih dahulu'
                          : 'Pilih Kota / Kabupaten...',
                      icon: Icons.location_city_outlined,
                      selectedItem: _selectedRegency,
                      isEnabled: _selectedProvince != null,
                      isLoading: _loadingRegencies,
                      items: _regencies,
                      disabledMessage: 'Pilih Provinsi terlebih dahulu!',
                      onChanged: _onRegencyChanged,
                    ),

                    // 3. Pilih Kecamatan (Filtered by Regency/City)
                    WilayahDropdownField(
                      label: 'Kecamatan',
                      hint: _selectedRegency == null
                          ? 'Pilih kota / kabupaten terlebih dahulu'
                          : 'Pilih Kecamatan...',
                      icon: Icons.holiday_village_outlined,
                      selectedItem: _selectedDistrict,
                      isEnabled: _selectedRegency != null,
                      isLoading: _loadingDistricts,
                      items: _districts,
                      disabledMessage: 'Pilih Kota / Kabupaten terlebih dahulu!',
                      onChanged: _onDistrictChanged,
                    ),

                    // 4. Pilih Desa / Kelurahan (Filtered by District)
                    WilayahDropdownField(
                      label: 'Desa / Kelurahan',
                      hint: _selectedDistrict == null
                          ? 'Pilih kecamatan terlebih dahulu'
                          : 'Pilih Desa / Kelurahan...',
                      icon: Icons.house_outlined,
                      selectedItem: _selectedVillage,
                      isEnabled: _selectedDistrict != null,
                      isLoading: _loadingVillages,
                      items: _villages,
                      disabledMessage: 'Pilih Kecamatan terlebih dahulu!',
                      onChanged: _onVillageChanged,
                    ),

                    const SizedBox(height: 4),

                    // 5. Alamat Lengkap
                    TextField(
                      controller: alamatC,
                      focusNode: alamatFocus,
                      maxLines: 2,
                      onTap: () {
                        alamatFocus.requestFocus();
                        SystemChannels.textInput.invokeMethod('TextInput.show');
                      },
                      onTapOutside: (_) => FocusScope.of(context).unfocus(),
                      style: AppFonts.body(),
                      decoration: _inputDecoration(
                        labelText: 'Alamat Lengkap',
                        hintText: 'Nama jalan, nomor rumah, RT/RW, nomor unit, patokan',
                        prefixIcon: const Icon(Icons.home_outlined, size: 20),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Bagian 3: Pin Lokasi Maps (Interactive Card)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.primarySoft,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.pin_drop_rounded,
                                color: AppColors.primary,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Pin Lokasi Maps',
                              style: AppFonts.heading(size: 14, color: AppColors.primary),
                            ),
                          ],
                        ),
                        TextButton.icon(
                          onPressed: _bukaPetaPin,
                          icon: const Icon(Icons.map_outlined, size: 16),
                          label: const Text('Buka Peta'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Visual Map Preview Card with Pin
                    InkWell(
                      onTap: _bukaPetaPin,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 110,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: CustomPaint(
                                  painter: _MiniMapBackgroundPainter(),
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.white.withValues(alpha: 0.1),
                                      Colors.black.withValues(alpha: 0.35),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.red.withValues(alpha: 0.4),
                                          blurRadius: 8,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.location_on,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.75),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Ketuk untuk ubah pin',
                                      style: AppFonts.body(
                                        size: 10,
                                        color: Colors.white,
                                        weight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: pinC,
                      focusNode: pinFocus,
                      style: AppFonts.body(size: 13),
                      decoration: _inputDecoration(
                        labelText: 'Koordinat Pin Maps (Lat, Long)',
                        hintText: 'Pilih titik di peta',
                        prefixIcon: const Icon(Icons.my_location, size: 18),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.open_in_new, size: 18),
                          tooltip: 'Pilih di Peta',
                          onPressed: _bukaPetaPin,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 14,
                          color: AppColors.teksAbu,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Area Pin: $_pinLabel',
                            style: AppFonts.body(size: 11, color: AppColors.teksAbu),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _isRegistering ? null : _register,
                child: _isRegistering
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'Daftar Sekarang',
                        style: AppFonts.heading(size: 16, color: Colors.white),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniMapBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final waterPaint = Paint()
      ..color = const Color(0xFFCCE4F7)
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke;
    final path = Path();
    path.moveTo(-20, size.height * 0.7);
    path.cubicTo(
      size.width * 0.3,
      size.height * 0.4,
      size.width * 0.7,
      size.height * 0.8,
      size.width + 20,
      size.height * 0.3,
    );
    canvas.drawPath(path, waterPaint);

    final streetPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 6;
    canvas.drawLine(
      Offset(-10, size.height * 0.3),
      Offset(size.width + 10, size.height * 0.3),
      streetPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.4, -10),
      Offset(size.width * 0.4, size.height + 10),
      streetPaint,
    );
    canvas.drawLine(
      Offset(-10, size.height * 0.85),
      Offset(size.width + 10, size.height * 0.85),
      streetPaint,
    );

    final highway = Paint()
      ..color = const Color(0xFFFFD54F)
      ..strokeWidth = 8;
    canvas.drawLine(
      Offset(size.width * 0.65, -10),
      Offset(size.width * 0.65, size.height + 10),
      highway,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

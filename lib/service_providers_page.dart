import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _serviceTypes = <String>[
  'پمپ‌سازی و کلرسازی',
  'خدمات آبگرمکن، پکیج و رادیات',
  'خدمات بالابر ساختمانی',
  'سیم‌پیچی دینام',
  'در و پنجره UPVC',
  'در چوبی و ضدسرقت',
  'آهنگری',
  'جوشکار سیار',
  'شیشه‌بری',
];

const _servicePurple = Color(0xFF7139A8);
const _servicePink = Color(0xFFE84B91);

class ServiceProvidersPage extends StatefulWidget {
  final String service;
  final String city;

  const ServiceProvidersPage({
    super.key,
    required this.service,
    this.city = '',
  });

  @override
  State<ServiceProvidersPage> createState() => _ServiceProvidersPageState();
}

class _ServiceProvidersPageState extends State<ServiceProvidersPage> {
  static const _storageKey = 'irana_service_providers_v1';
  List<Map<String, dynamic>> _providers = [];
  bool _loading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadProviders();
  }

  Future<void> _loadProviders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _providers = decoded
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList();
        }
      }
    } catch (_) {
      _providers = [];
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _saveProviders() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_providers));
  }

  List<Map<String, dynamic>> get _visibleProviders {
    final query = _query.trim().toLowerCase();
    return _providers.where((provider) {
      final services = provider['services'] is List
          ? (provider['services'] as List).map((e) => e.toString()).toList()
          : <String>[];
      if (!services.contains(widget.service)) return false;
      final city = widget.city.trim().toLowerCase();
      if (city.isNotEmpty && (provider['city']?.toString() ?? '').trim().toLowerCase() != city) {
        return false;
      }
      if (query.isEmpty) return true;
      final searchable = [
        provider['name']?.toString() ?? '',
        provider['shopName']?.toString() ?? '',
        provider['city']?.toString() ?? '',
        provider['about']?.toString() ?? '',
        ...services,
      ].join(' ').toLowerCase();
      return searchable.contains(query);
    }).toList();
  }

  Future<void> _registerProvider() async {
    final name = TextEditingController();
    final shopName = TextEditingController();
    final phone = TextEditingController();
    final city = TextEditingController(text: widget.city);
    final address = TextEditingController();
    final about = TextEditingController();
    final selected = <String>{widget.service};
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (dialogContext, refresh) => AlertDialog(
            title: const Text('ثبت‌نام ارائه‌دهنده خدمات'),
            content: SizedBox(
              width: 520,
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'اطلاعاتت را وارد کن تا مشتری‌ها بتوانند خدماتت را در شهر خودشان پیدا کنند.',
                        style: TextStyle(color: Colors.black54, height: 1.6),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: name,
                        decoration: const InputDecoration(labelText: 'نام و نام خانوادگی *', border: OutlineInputBorder()),
                        validator: (value) => value == null || value.trim().isEmpty ? 'نام را وارد کن' : null,
                      ),
                      const SizedBox(height: 9),
                      TextFormField(
                        controller: phone,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(labelText: 'شماره تماس *', border: OutlineInputBorder()),
                        validator: (value) => value == null || value.trim().isEmpty ? 'شماره تماس را وارد کن' : null,
                      ),
                      const SizedBox(height: 9),
                      TextFormField(
                        controller: shopName,
                        decoration: const InputDecoration(labelText: 'نام مغازه یا کارگاه (اختیاری)', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 9),
                      TextFormField(
                        controller: city,
                        decoration: const InputDecoration(labelText: 'شهر محل فعالیت *', border: OutlineInputBorder()),
                        validator: (value) => value == null || value.trim().isEmpty ? 'شهر را وارد کن' : null,
                      ),
                      const SizedBox(height: 9),
                      TextFormField(
                        controller: address,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'نشانی مغازه یا محل کار (اختیاری)',
                          helperText: 'اگر سیار یا بدون مغازه هستی، خالی بگذار.',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text('تخصص‌هایی که ارائه می‌کنی', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 7),
                      Wrap(
                        spacing: 6,
                        runSpacing: 2,
                        children: [
                          for (final item in _serviceTypes)
                            FilterChip(
                              label: Text(item),
                              selected: selected.contains(item),
                              onSelected: (value) => refresh(() {
                                if (value) {
                                  selected.add(item);
                                } else {
                                  selected.remove(item);
                                }
                              }),
                            ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      TextFormField(
                        controller: about,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'توضیحات خدمات و سابقه کار (اختیاری)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('انصراف'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _servicePurple),
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;
                  if (selected.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('حداقل یک تخصص انتخاب کن.')),
                    );
                    return;
                  }
                  Navigator.pop(dialogContext, {
                    'name': name.text.trim(),
                    'phone': phone.text.trim(),
                    'shopName': shopName.text.trim(),
                    'city': city.text.trim(),
                    'address': address.text.trim(),
                    'about': about.text.trim(),
                    'services': selected.toList(),
                    'createdAt': DateTime.now().toIso8601String(),
                  });
                },
                child: const Text('ثبت اطلاعات'),
              ),
            ],
          ),
        ),
      ),
    );

    name.dispose();
    shopName.dispose();
    phone.dispose();
    city.dispose();
    address.dispose();
    about.dispose();

    if (result == null || !mounted) return;
    setState(() => _providers.insert(0, result));
    await _saveProviders();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('اطلاعات ارائه‌دهنده خدمات روی این دستگاه ذخیره شد.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final providers = _visibleProviders;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF9FC),
        appBar: AppBar(
          title: Text(widget.service),
          backgroundColor: Colors.white,
          foregroundColor: _servicePurple,
          elevation: 0,
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _registerProvider,
          backgroundColor: _servicePurple,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.person_add_alt_1_rounded),
          label: const Text('ثبت‌نام ارائه‌دهنده'),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
                children: [
                  Container(
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_servicePurple, _servicePink],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('پیدا کردن متخصص', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Text(
                          widget.city.isEmpty ? 'متخصص‌های این حوزه را پیدا کن یا خدماتت را ثبت کن.' : 'ارائه‌دهندگان خدمات در شهر ${widget.city}',
                          style: const TextStyle(color: Colors.white, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 13),
                  TextField(
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: 'جستجو در نام، مغازه یا توضیحات',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (providers.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                      child: const Column(
                        children: [
                          Icon(Icons.home_repair_service_outlined, size: 48, color: _servicePurple),
                          SizedBox(height: 10),
                          Text('هنوز ارائه‌دهنده‌ای برای این تخصص ثبت نشده', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                          SizedBox(height: 6),
                          Text('اگر در این زمینه کار می‌کنی، از دکمه ثبت‌نام استفاده کن.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, height: 1.6)),
                        ],
                      ),
                    )
                  else
                    for (final provider in providers)
                      Card(
                        color: Colors.white,
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17), side: BorderSide(color: _servicePurple.withOpacity(.10))),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const CircleAvatar(
                                    backgroundColor: Color(0xFFF0E7F7),
                                    child: Icon(Icons.handyman_rounded, color: _servicePurple),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(provider['name']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                        if ((provider['shopName']?.toString() ?? '').isNotEmpty)
                                          Text(provider['shopName'].toString(), style: const TextStyle(color: Colors.black54)),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.verified_user_outlined, color: Colors.black38),
                                ],
                              ),
                              const Divider(height: 22),
                              Text('شهر: ${provider['city'] ?? '—'}'),
                              if ((provider['address']?.toString() ?? '').isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 5),
                                  child: Text('نشانی: ${provider['address']}'),
                                ),
                              if ((provider['about']?.toString() ?? '').isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 7),
                                  child: Text(provider['about'].toString(), style: const TextStyle(height: 1.5)),
                                ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  for (final service in (provider['services'] as List? ?? const []))
                                    Chip(label: Text(service.toString()), visualDensity: VisualDensity.compact),
                                ],
                              ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('شماره تماس: ${provider['phone'] ?? 'ثبت نشده'}')),
                                    );
                                  },
                                  icon: const Icon(Icons.phone_outlined),
                                  label: const Text('نمایش شماره تماس'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  const SizedBox(height: 12),
                  const Text(
                    'اطلاعات فعلاً روی همین گوشی ذخیره می‌شود؛ برای نمایش آگهی‌ها و ارائه‌دهندگان در گوشی‌های دیگر، اتصال سرور لازم است.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.black54, height: 1.6),
                  ),
                ],
              ),
      ),
    );
  }
}

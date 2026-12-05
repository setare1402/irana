import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _trades = <String>[
  'استادکار','نیروی ساده','گچ‌کار','سنگ‌کار','کاشی‌کار','سفت‌کار',
  'جوشکار خرده','اسکلت‌کار فلزی','آرماتوربند','لوله‌کش آب و فاضلاب',
  'لوله‌کش گاز','برق‌کار','سیم‌پیچ','راویزکار','کامپوزیت‌کار',
  'نقاش ساختمان','نقاش در و پنجره','تیرچه‌کار','سقف کاذب',
  'شاسی‌کشی نما و راویز','آجرنما','قیر و ایزوگام‌کار','نصاب آیفون و خدمات',
];

class WorkforcePage extends StatefulWidget {
  const WorkforcePage({super.key});
  @override
  State<WorkforcePage> createState() => _WorkforcePageState();
}

class _WorkforcePageState extends State<WorkforcePage> {
  static const _key = 'irana_workforce_profile_v1';
  Map<String, dynamic>? profile;
  bool loading = true;
  String search = '';
  String tradeFilter = 'همه تخصص‌ها';
  String statusFilter = 'همه وضعیت‌ها';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key);
      if (raw != null) {
        final value = jsonDecode(raw);
        if (value is Map) profile = Map<String, dynamic>.from(value);
      }
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> _save(Map<String, dynamic> value) async {
    await (await SharedPreferences.getInstance()).setString(_key, jsonEncode(value));
    if (mounted) setState(() => profile = value);
  }

  Future<void> _editProfile() async {
    final old = profile ?? <String, dynamic>{};
    final name = TextEditingController(text: old['name']?.toString() ?? '');
    final phone = TextEditingController(text: old['phone']?.toString() ?? '');
    final shopName = TextEditingController(text: old['shopName']?.toString() ?? '');
    final city = TextEditingController(text: old['city']?.toString() ?? '');
    final cities = TextEditingController(text: (old['cities'] is List) ? (old['cities'] as List).join('، ') : '');
    final experience = TextEditingController(text: old['experience']?.toString() ?? '');
    final skills = TextEditingController(text: old['skills']?.toString() ?? '');
    final about = TextEditingController(text: old['about']?.toString() ?? '');
    final selected = <String>{};
    if (old['trades'] is List) selected.addAll((old['trades'] as List).map((e) => e.toString()));
    var online = old['online'] != false;
    var status = old['status']?.toString() ?? 'بیکار';
    var photo = old['photo']?.toString() ?? '';

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (dctx, refresh) => AlertDialog(
            title: const Text('پروفایل نیروی کار'),
            content: SizedBox(
              width: 520,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: InkWell(
                        onTap: () async {
                          final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
                          if (picked != null) refresh(() => photo = picked.path);
                        },
                        child: CircleAvatar(
                          radius: 40,
                          backgroundImage: photo.isNotEmpty && File(photo).existsSync() ? FileImage(File(photo)) : null,
                          child: photo.isEmpty || !File(photo).existsSync() ? const Icon(Icons.add_a_photo_outlined) : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(controller: name, decoration: const InputDecoration(labelText: 'نام و نام خانوادگی *')),
                    const SizedBox(height: 8),
                    TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'شماره تماس')),
                    const SizedBox(height: 8),
                    TextField(controller: shopName, decoration: const InputDecoration(labelText: 'نام مغازه یا کارگاه (اختیاری)')),
                    const SizedBox(height: 14),
                    const Text('انتخاب رسته و تخصص (امکان انتخاب چند مورد)', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 2,
                      children: [
                        for (final item in _trades)
                          FilterChip(
                            label: Text(item),
                            selected: selected.contains(item),
                            onSelected: (v) => refresh(() { if (v) { selected.add(item); } else { selected.remove(item); } }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(controller: experience, decoration: const InputDecoration(labelText: 'سابقه کاری')),
                    const SizedBox(height: 8),
                    TextField(controller: skills, maxLines: 2, decoration: const InputDecoration(labelText: 'مهارت‌ها و توانایی‌ها')),
                    const SizedBox(height: 8),
                    TextField(controller: about, maxLines: 3, decoration: const InputDecoration(labelText: 'توضیحات و نمونه تجربه کاری')),
                    const SizedBox(height: 8),
                    TextField(controller: city, decoration: const InputDecoration(labelText: 'شهر محل سکونت *')),
                    const SizedBox(height: 8),
                    TextField(controller: cities, maxLines: 2, decoration: const InputDecoration(
                      labelText: 'شهرهای مورد نظر برای دریافت کار *',
                      hintText: 'مثلاً تهران، کرج، قزوین',
                      helperText: 'شهرها را با ویرگول از هم جدا کنید.',
                    )),
                    const SizedBox(height: 12),
                    const Text('وضعیت حضور در برنامه', style: TextStyle(fontWeight: FontWeight.bold)),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(online ? 'آنلاین' : 'آفلاین'),
                      value: online,
                      onChanged: (v) => refresh(() => online = v),
                    ),
                    const Divider(),
                    const Text('وضعیت شغلی', style: TextStyle(fontWeight: FontWeight.bold)),
                    RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('بیکار — آماده دریافت پیشنهاد کار'),
                      value: 'بیکار', groupValue: status,
                      onChanged: (v) => refresh(() => status = v ?? 'بیکار'),
                    ),
                    RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('مشغول — فعلاً سر کار هستم'),
                      value: 'مشغول', groupValue: status,
                      onChanged: (v) => refresh(() => status = v ?? 'مشغول'),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dctx), child: const Text('انصراف')),
              FilledButton(
                onPressed: () async {
                  final workCities = cities.text.split(RegExp(r'[,،]')).map((e) => e.trim()).where((e) => e.isNotEmpty).toSet().toList();
                  if (name.text.trim().isEmpty || city.text.trim().isEmpty || selected.isEmpty || workCities.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('نام، تخصص، شهر سکونت و شهرهای دریافت کار الزامی است.')));
                    return;
                  }
                  await _save({
                    'name': name.text.trim(), 'phone': phone.text.trim(),
                    'shopName': shopName.text.trim(),
                    'trades': selected.toList(), 'experience': experience.text.trim(),
                    'skills': skills.text.trim(), 'about': about.text.trim(),
                    'city': city.text.trim(), 'cities': workCities,
                    'online': online, 'status': status, 'photo': photo,
                  });
                  if (dctx.mounted) Navigator.pop(dctx);
                },
                child: const Text('ذخیره پروفایل'),
              ),
            ],
          ),
        ),
      ),
    );
    name.dispose(); phone.dispose(); shopName.dispose(); city.dispose(); cities.dispose();
    experience.dispose(); skills.dispose(); about.dispose();
  }

  Future<void> _setOnline(bool value) async {
    if (profile == null) return;
    final updated = Map<String, dynamic>.from(profile!)..['online'] = value;
    await _save(updated);
  }

  Future<void> _setStatus(String value) async {
    if (profile == null) return;
    final updated = Map<String, dynamic>.from(profile!)..['status'] = value;
    await _save(updated);
  }

  List<String> get _myTrades => profile?['trades'] is List
      ? (profile!['trades'] as List).map((e) => e.toString()).toList() : [];

  bool get _matches {
    if (profile == null) return false;
    final cities = profile!['cities'] is List ? profile!['cities'] as List : [];
    final text = <String>[
      profile!['name']?.toString() ?? '', profile!['city']?.toString() ?? '',
      ..._myTrades, ...cities.map((e) => e.toString()),
    ].join(' ').toLowerCase();
    if (search.trim().isNotEmpty && !text.contains(search.trim().toLowerCase())) return false;
    if (tradeFilter != 'همه تخصص‌ها' && !_myTrades.contains(tradeFilter)) return false;
    if (statusFilter != 'همه وضعیت‌ها' && profile!['status'] != statusFilter) return false;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    if (loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('نیروی کار'),
          actions: [IconButton(onPressed: _editProfile, tooltip: 'ثبت یا ویرایش پروفایل', icon: const Icon(Icons.person_add_alt_1_rounded))],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _editProfile,
          icon: const Icon(Icons.edit_note_rounded),
          label: Text(profile == null ? 'ثبت‌نام نیروی کار' : 'ویرایش پروفایل'),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 90),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: primary.withOpacity(.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: primary.withOpacity(.16)),
              ),
              child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('معرفی نیروی کار و دریافت پیشنهاد شغلی', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                SizedBox(height: 6),
                Text('تخصص، شهر محل سکونت و شهرهایی را که مایلید از آن‌ها کار بگیرید ثبت کنید.', style: TextStyle(height: 1.7)),
              ]),
            ),
            const SizedBox(height: 14),
            if (profile == null)
              Card(child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  Icon(Icons.engineering_rounded, size: 48, color: primary),
                  const SizedBox(height: 10),
                  const Text('هنوز پروفایل کاری نساخته‌اید', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  const Text('پروفایل خود را بسازید تا اطلاعات کاری‌تان ثبت شود.', textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton.icon(onPressed: _editProfile, icon: const Icon(Icons.add), label: const Text('ساخت پروفایل کاری')),
                ]),
              ))
            else ...[
              _myProfileCard(primary),
              const SizedBox(height: 20),
              const Text('جستجوی نیروی کار', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 9),
              TextField(
                onChanged: (v) => setState(() => search = v),
                decoration: const InputDecoration(hintText: 'جستجو بر اساس نام، تخصص یا شهر', prefixIcon: Icon(Icons.search_rounded)),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: tradeFilter, isExpanded: true,
                decoration: const InputDecoration(labelText: 'فیلتر تخصص'),
                items: [const DropdownMenuItem(value: 'همه تخصص‌ها', child: Text('همه تخصص‌ها')), ..._trades.map((t) => DropdownMenuItem(value: t, child: Text(t)))],
                onChanged: (v) => setState(() => tradeFilter = v ?? 'همه تخصص‌ها'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: statusFilter, isExpanded: true,
                decoration: const InputDecoration(labelText: 'وضعیت شغلی'),
                items: const [
                  DropdownMenuItem(value: 'همه وضعیت‌ها', child: Text('همه وضعیت‌ها')),
                  DropdownMenuItem(value: 'بیکار', child: Text('فقط افراد بیکار')),
                  DropdownMenuItem(value: 'مشغول', child: Text('فقط افراد مشغول')),
                ],
                onChanged: (v) => setState(() => statusFilter = v ?? 'همه وضعیت‌ها'),
              ),
              const SizedBox(height: 12),
              if (_matches) _workerCard(profile!) else const Padding(
                padding: EdgeInsets.all(20),
                child: Text('نیرویی با این مشخصات پیدا نشد.', textAlign: TextAlign.center),
              ),
              const SizedBox(height: 10),
              const Text('فعلاً پروفایل روی همین دستگاه ذخیره می‌شود. نمایش پروفایل سایر کاربران، آنلاین بودن زنده و دریافت درخواست کار پس از اتصال سرور فعال خواهد شد.', style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.6)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _myProfileCard(Color primary) {
    final online = profile!['online'] == true;
    final status = profile!['status']?.toString() ?? 'بیکار';
    final photo = profile!['photo']?.toString() ?? '';
    return Card(child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(children: [
        Row(children: [
          CircleAvatar(
            radius: 29,
            backgroundImage: photo.isNotEmpty && File(photo).existsSync() ? FileImage(File(photo)) : null,
            child: photo.isEmpty || !File(photo).existsSync() ? Icon(Icons.person, color: primary) : null,
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(profile!['name']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text('محل سکونت: ${profile!['city'] ?? '—'}'),
            if ((profile!['shopName']?.toString() ?? '').trim().isNotEmpty)
              Text('کارگاه/محل فعالیت: ${profile!['shopName']}'),
            Text(_myTrades.join('، '), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
          ])),
        ]),
        const Divider(height: 22),
        Row(children: [
          Icon(Icons.circle, size: 10, color: online ? Colors.green : Colors.grey),
          const SizedBox(width: 7),
          Expanded(child: Text(online ? 'آنلاین' : 'آفلاین')),
          Switch(value: online, onChanged: _setOnline),
        ]),
        Row(children: [
          const Expanded(child: Text('وضعیت شغلی', style: TextStyle(fontWeight: FontWeight.w600))),
          ChoiceChip(label: const Text('بیکار'), selected: status == 'بیکار', selectedColor: Colors.green.withOpacity(.18), onSelected: (_) => _setStatus('بیکار')),
          const SizedBox(width: 7),
          ChoiceChip(label: const Text('مشغول'), selected: status == 'مشغول', selectedColor: Colors.orange.withOpacity(.2), onSelected: (_) => _setStatus('مشغول')),
        ]),
        if (profile!['cities'] is List)
          Align(alignment: Alignment.centerRight, child: Text('شهرهای دریافت کار: ${(profile!['cities'] as List).join('، ')}', style: const TextStyle(fontSize: 12))),
      ]),
    ));
  }

  Widget _workerCard(Map<String, dynamic> item) {
    final photo = item['photo']?.toString() ?? '';
    final online = item['online'] == true;
    final status = item['status']?.toString() ?? 'بیکار';
    return Card(child: ListTile(
      contentPadding: const EdgeInsets.all(12),
      leading: CircleAvatar(
        radius: 27,
        backgroundImage: photo.isNotEmpty && File(photo).existsSync() ? FileImage(File(photo)) : null,
        child: photo.isEmpty || !File(photo).existsSync() ? const Icon(Icons.engineering_rounded) : null,
      ),
      title: Text(item['name']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text('${_myTrades.join('، ')}\n${item['shopName'] ?? ''} ${item['city'] ?? ''} | ${status} | ${online ? 'آنلاین' : 'آفلاین'}', style: const TextStyle(height: 1.6)),
      isThreeLine: true,
      trailing: Icon(status == 'بیکار' ? Icons.work_outline : Icons.work_history_outlined, color: status == 'بیکار' ? Colors.green : Colors.orange),
    ));
  }
}

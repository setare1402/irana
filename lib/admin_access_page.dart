import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _permissionGroups = <String, List<String>>{
  'مدیریت کاربران ایرانا': ['مشاهده و جست‌وجوی کاربران','ویرایش اطلاعات حساب کاربران','اخطار به کاربران','محدودسازی و مسدودسازی حساب','رفع مسدودی کاربران','رسیدگی به اعتراض کاربران'],
  'محتوا و فعالیت‌های اجتماعی': ['مشاهده و مدیریت پست‌ها','مدیریت استوری‌ها و ویدئوها','مدیریت دیدگاه‌ها','مدیریت محتوای گزارش‌شده','حذف یا محدودسازی محتوای خلاف مقررات'],
  'نظارت و رسیدگی به تخلفات': ['مشاهده گزارش‌های تخلف','رسیدگی به گزارش کاربران','مدیریت هشدارها و محدودیت‌ها','رسیدگی به درخواست تجدیدنظر','مشاهده سوابق اقدامات مدیریتی'],
  'پیام‌رسانی و پشتیبانی ایرانا': ['رسیدگی به درخواست‌های پشتیبانی','مدیریت پیام‌های پشتیبانی','ارسال اطلاعیه عمومی','مدیریت کانال اطلاع‌رسانی ایرانا'],
  'تبلیغات و امکانات برنامه': ['مدیریت تبلیغات داخل ایرانا','مدیریت امکانات ویژه و اشتراک‌ها','تنظیم نمایش بخش‌های برنامه'],
  'آمار و گزارش‌های برنامه': ['مشاهده آمار کاربران','مشاهده آمار فعالیت و بازدید','دریافت گزارش‌های مدیریتی'],
  'تنظیمات و امنیت برنامه': ['مدیریت تنظیمات عمومی ایرانا','مدیریت زبان‌ها و ظاهر برنامه','مشاهده گزارش‌های امنیتی','مدیریت تنظیمات اطلاع‌رسانی'],
  'مدیریت مدیران فروشگاه‌ها': ['مشاهده فهرست مدیران فروشگاه‌ها','افزودن و تعریف مدیر فروشگاه جدید','ویرایش اطلاعات مدیران فروشگاه','تعیین و تغییر سطح دسترسی مدیر فروشگاه','فعال یا غیرفعال‌کردن مدیر فروشگاه','حذف مدیر فروشگاه'],
};

class IranaAdminAccessPage extends StatefulWidget {
  const IranaAdminAccessPage({super.key});
  @override
  State<IranaAdminAccessPage> createState() => _IranaAdminAccessPageState();
}

class _IranaAdminAccessPageState extends State<IranaAdminAccessPage> {
  static const _storageKey = 'irana_admin_access_v1';
  static const _storeManagersKey = 'irana_store_managers_v1';
  final List<Map<String, dynamic>> _admins = [];
  final List<Map<String, dynamic>> _storeManagers = [];
  final Map<String, List<String>> _customPermissions = {};
  int _selectedAdmin = 0;
  bool _loading = true;

  List<String> get _allPermissions => [
    ..._permissionGroups.values.expand((items) => items),
    ..._customPermissions.values.expand((items) => items),
  ];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    final storeManagersRaw = prefs.getString(_storeManagersKey);
    if (storeManagersRaw != null) {
      try {
        final records = jsonDecode(storeManagersRaw) as List;
        _storeManagers.addAll(records.map((item) => Map<String, dynamic>.from(item as Map)));
      } catch (_) { _storeManagers.clear(); }
    }
    if (raw != null) {
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        final custom = Map<String, dynamic>.from(data['custom'] as Map? ?? {});
        custom.forEach((key, value) { _customPermissions[key] = List<String>.from(value as List); });
        for (final item in (data['admins'] as List? ?? const [])) {
          final admin = Map<String, dynamic>.from(item as Map);
          final oldPermissions = List<String>.from(admin['permissions'] as List? ?? []);
          admin['permissions'] = oldPermissions.where(_allPermissions.contains).toList();
          _admins.add(admin);
        }
      } catch (_) { _admins.clear(); _customPermissions.clear(); }
    }
    if (_admins.isEmpty) {
      _admins.add({'name':'مدیر نمونه','role':'مدیر پشتیبانی برنامه','enabled':true,'permissions':['رسیدگی به درخواست‌های پشتیبانی','مدیریت پیام‌های پشتیبانی']});
    }
    if (mounted) setState(() => _loading = false);
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode({'admins':_admins,'custom':_customPermissions}));
    await prefs.setString(_storeManagersKey, jsonEncode(_storeManagers));
  }

  Future<void> _addAdmin() async {
    final name = TextEditingController();
    final role = TextEditingController();
    final selected = <String>{};
    final availableGroups = <String, List<String>>{..._permissionGroups, ..._customPermissions};
    final result = await showDialog<Map<String, dynamic>>(context: context, builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, refreshDialog) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تعریف مدیر برنامه ایرانا'),
          content: SizedBox(
            width: double.maxFinite,
            height: MediaQuery.of(dialogContext).size.height * 0.62,
            child: Column(children: [
              const Text('این مدیر برای مدیریت کلی اپلیکیشن ایرانا تعریف می‌شود؛ حساب فروشگاه‌ها و خدمات‌کاران در این بخش ساخته نمی‌شود.'),
              const SizedBox(height: 10),
              TextField(controller: name, decoration: const InputDecoration(labelText:'نام و نام خانوادگی مدیر')),
              const SizedBox(height: 8),
              TextField(controller: role, decoration: const InputDecoration(labelText:'عنوان مسئولیت در ایرانا')),
              const Divider(height: 22),
              const Align(alignment: Alignment.centerRight, child: Text('سطح دسترسی مدیر را همین‌جا مشخص کن', style: TextStyle(fontWeight: FontWeight.bold))),
              const SizedBox(height: 6),
              Expanded(child: ListView(children: availableGroups.entries.map((entry) => ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(entry.value.where(selected.contains).length.toString()+' از '+entry.value.length.toString()+' انتخاب شده'),
                children: entry.value.map((permission) => CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: selected.contains(permission),
                  title: Text(permission, style: const TextStyle(fontSize: 13)),
                  onChanged: (value) => refreshDialog(() {
                    if (value == true) { selected.add(permission); } else { selected.remove(permission); }
                  }),
                )).toList(),
              )).toList())),
              Align(alignment: Alignment.centerRight, child: Text('دسترسی انتخاب‌شده: '+selected.length.toString(), style: const TextStyle(fontWeight: FontWeight.bold))),
            ]),
          ),
          actions: [
            TextButton(onPressed:()=>Navigator.pop(dialogContext), child:const Text('انصراف')),
            FilledButton(onPressed:(){
              if(name.text.trim().isEmpty || role.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('نام مدیر و عنوان مسئولیت را وارد کن')));
                return;
              }
              Navigator.pop(dialogContext, {'name':name.text.trim(),'role':role.text.trim(),'permissions':selected.toList()});
            }, child:const Text('ثبت مدیر و دسترسی‌ها')),
          ],
        ),
      ),
    ));
    name.dispose(); role.dispose();
    if(result==null) return;
    setState(() {
      _admins.add({'name':result['name'],'role':result['role'],'enabled':true,'permissions':List<String>.from(result['permissions'] as List)});
      _selectedAdmin=_admins.length-1;
    });
    await _save();
  }

  Future<void> _addStoreManager() async {
    final name = TextEditingController();
    final phone = TextEditingController();
    final storeName = TextEditingController();
    final storeId = TextEditingController();
    final selected = <String>{
      'مشاهده سفارش‌های فروشگاه',
      'مدیریت موجودی و کالاهای فروشگاه',
    };
    const storePermissions = <String>[
      'مشاهده سفارش‌های فروشگاه',
      'تغییر وضعیت سفارش‌های فروشگاه',
      'مدیریت موجودی و کالاهای فروشگاه',
      'ویرایش اطلاعات و قیمت کالاهای فروشگاه',
      'مشاهده پیام‌های مربوط به سفارش‌های فروشگاه',
      'مدیریت هماهنگی ارسال و تحویل فروشگاه',
      'مشاهده گزارش فروش همین فروشگاه',
    ];
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, refreshDialog) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('افزودن مدیر فروشگاه جدید'),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('این مدیر فقط به یک فروشگاه مشخص متصل می‌شود و مجوزهایش فقط در محدوده همان فروشگاه اعتبار دارند.'),
                    const SizedBox(height: 10),
                    TextField(controller: name, decoration: const InputDecoration(labelText: 'نام و نام خانوادگی مدیر فروشگاه')),
                    TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'شماره تماس یا شناسه حساب')),
                    const Divider(height: 22),
                    TextField(controller: storeName, decoration: const InputDecoration(labelText: 'نام فروشگاه')),
                    TextField(controller: storeId, decoration: const InputDecoration(labelText: 'شناسه اختصاصی فروشگاه')),
                    const Divider(height: 22),
                    const Align(alignment: Alignment.centerRight, child: Text('سطح دسترسی در همین فروشگاه', style: TextStyle(fontWeight: FontWeight.bold))),
                    ...storePermissions.map((permission) => CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      value: selected.contains(permission),
                      title: Text(permission, style: const TextStyle(fontSize: 13)),
                      onChanged: (value) => refreshDialog(() {
                        if (value == true) { selected.add(permission); } else { selected.remove(permission); }
                      }),
                    )),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('انصراف')),
              FilledButton(
                onPressed: () {
                  if ([name.text, phone.text, storeName.text, storeId.text].any((value) => value.trim().isEmpty)) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اطلاعات مدیر و فروشگاه را کامل وارد کن')));
                    return;
                  }
                  Navigator.pop(dialogContext, {
                    'name': name.text.trim(),
                    'phone': phone.text.trim(),
                    'storeName': storeName.text.trim(),
                    'storeId': storeId.text.trim(),
                    'permissions': selected.toList(),
                  });
                },
                child: const Text('ثبت مدیر فروشگاه'),
              ),
            ],
          ),
        ),
      ),
    );
    name.dispose(); phone.dispose(); storeName.dispose(); storeId.dispose();
    if (result == null) return;
    if (_storeManagers.any((item) => item['storeId'] == result['storeId'] && item['phone'] == result['phone'])) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('این مدیر برای این فروشگاه قبلاً ثبت شده است')));
      return;
    }
    setState(() {
      _storeManagers.add({
        ...result,
        'enabled': true,
        'scope': 'single_store',
      });
    });
    await _save();
  }

  Future<void> _toggleStoreManager(int index, bool enabled) async {
    setState(() => _storeManagers[index]['enabled'] = enabled);
    await _save();
  }

  Future<void> _removeStoreManager(int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('حذف مدیر فروشگاه'),
          content: Text('دسترسی مدیر «${_storeManagers[index]['name']}» از فروشگاه «${_storeManagers[index]['storeName']}» حذف شود؟'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('انصراف')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('حذف')),
          ],
        ),
      ),
    );
    if (confirmed != true) return;
    setState(() => _storeManagers.removeAt(index));
    await _save();
  }

  Future<void> _addPermission() async {
    final group = TextEditingController();
    final permission = TextEditingController();
    final result = await showDialog<List<String>>(context:context,builder:(context)=>Directionality(
      textDirection:TextDirection.rtl,
      child:AlertDialog(
        title:const Text('افزودن گزینه دسترسی برنامه'),
        content:Column(mainAxisSize:MainAxisSize.min,children:[
          TextField(controller:group,decoration:const InputDecoration(labelText:'نام گروه')),
          const SizedBox(height:10),
          TextField(controller:permission,decoration:const InputDecoration(labelText:'نام دسترسی')),
        ]),
        actions:[
          TextButton(onPressed:()=>Navigator.pop(context),child:const Text('انصراف')),
          FilledButton(onPressed:(){
            if(group.text.trim().isEmpty || permission.text.trim().isEmpty) return;
            Navigator.pop(context,[group.text.trim(),permission.text.trim()]);
          },child:const Text('افزودن')),
        ],
      ),
    ));
    group.dispose(); permission.dispose();
    if(result==null) return;
    setState(() {
      final list=_customPermissions.putIfAbsent(result[0],()=>[]);
      if(!list.contains(result[1]) && !_allPermissions.contains(result[1])) list.add(result[1]);
    });
    await _save();
  }

  Future<void> _togglePermission(String permission,bool enabled) async {
    final permissions=List<String>.from(_admins[_selectedAdmin]['permissions'] as List? ?? []);
    if(enabled && !permissions.contains(permission)) permissions.add(permission);
    if(!enabled) permissions.remove(permission);
    setState(()=>_admins[_selectedAdmin]['permissions']=permissions);
    await _save();
  }

  Future<void> _toggleAdmin(bool enabled) async {
    setState(()=>_admins[_selectedAdmin]['enabled']=enabled);
    await _save();
  }

  Future<void> _removeAdmin() async {
    if(_admins.length<=1) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('حداقل یک مدیر نمونه در فهرست باقی می‌ماند')));
      return;
    }
    final confirmed=await showDialog<bool>(context:context,builder:(context)=>Directionality(
      textDirection:TextDirection.rtl,
      child:AlertDialog(
        title:const Text('حذف مدیر'),
        content:Text('مدیر «'+_admins[_selectedAdmin]['name'].toString()+'» حذف شود؟'),
        actions:[
          TextButton(onPressed:()=>Navigator.pop(context,false),child:const Text('انصراف')),
          FilledButton(onPressed:()=>Navigator.pop(context,true),child:const Text('حذف')),
        ],
      ),
    ));
    if(confirmed!=true) return;
    setState(() { _admins.removeAt(_selectedAdmin); _selectedAdmin=0; });
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    final colors=Theme.of(context).colorScheme;
    if(_loading) return const Scaffold(body:Center(child:CircularProgressIndicator()));
    final admin=_admins[_selectedAdmin];
    final active=List<String>.from(admin['permissions'] as List? ?? []);
    final groups=<String,List<String>>{..._permissionGroups,..._customPermissions};
    return Directionality(
      textDirection:TextDirection.rtl,
      child:Scaffold(
        appBar:AppBar(title:const Text('مدیریت دسترسی‌ها'),actions:[
          IconButton(tooltip:'افزودن مدیر برنامه ایرانا',onPressed:_addAdmin,icon:const Icon(Icons.admin_panel_settings)),
          IconButton(tooltip:'افزودن مدیر فروشگاه',onPressed:_addStoreManager,icon:const Icon(Icons.storefront)),
        ]),
        floatingActionButton:FloatingActionButton.extended(onPressed:_addPermission,icon:const Icon(Icons.add),label:const Text('افزودن دسترسی')),
        body:ListView(padding:const EdgeInsets.fromLTRB(14,8,14,100),children:[
          Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Row(children:[
              Icon(Icons.admin_panel_settings,color:colors.primary,size:28),
              const SizedBox(width:8),
              const Expanded(child:Text('مدیران اپلیکیشن اصلی ایرانا',style:TextStyle(fontWeight:FontWeight.bold,fontSize:16))),
              Text(_admins.length.toString()+' مدیر',style:TextStyle(color:colors.secondary)),
            ]),
            const SizedBox(height:8),
            const Text('این فهرست برای مدیران مرکزی اپلیکیشن ایراناست. مدیر کل هنگام تعریف هر مدیر می‌تواند جداگانه اجازه مشاهده، افزودن، ویرایش، تغییر دسترسی، فعال‌سازی یا حذف مدیران فروشگاه‌ها را بدهد.',style:TextStyle(fontSize:12)),
            const SizedBox(height:12),
            DropdownButtonFormField<int>(
              value:_selectedAdmin,
              decoration:const InputDecoration(labelText:'انتخاب مدیر برنامه'),
              items:List.generate(_admins.length,(index){
                final item=_admins[index];
                return DropdownMenuItem(value:index,child:Text(item['name'].toString()+' — '+item['role'].toString()));
              }),
              onChanged:(value)=>setState(()=>_selectedAdmin=value??0),
            ),
            const SizedBox(height:12),
            Row(children:[
              Expanded(child:Text(admin['enabled']==true?'وضعیت مدیر: فعال':'وضعیت مدیر: غیرفعال')),
              Switch(value:admin['enabled']==true,onChanged:_toggleAdmin),
              IconButton(tooltip:'حذف مدیر',onPressed:_removeAdmin,icon:const Icon(Icons.delete_outline,color:Colors.red)),
            ]),
            Text('دسترسی‌های فعال: '+active.length.toString(),style:TextStyle(color:colors.primary,fontWeight:FontWeight.w700)),
          ]))),
          const SizedBox(height:14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    const Icon(Icons.storefront),
                    const SizedBox(width: 8),
                    const Expanded(child: Text('مدیران فروشگاه‌ها', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                    Text('${_storeManagers.length} مدیر'),
                  ]),
                  const SizedBox(height: 6),
                  const Text('مدیران ایرانا فقط در صورتی می‌توانند این بخش را مدیریت کنند که مدیر کل، مجوزهای مربوط را برایشان فعال کرده باشد. هر مدیر فروشگاه نیز فقط به فروشگاه متصل به شناسه خودش دسترسی دارد.', style: TextStyle(fontSize: 12)),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: _addStoreManager,
                      icon: const Icon(Icons.person_add_alt_1),
                      label: const Text('افزودن مدیر فروشگاه جدید'),
                    ),
                  ),
                  if (_storeManagers.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('هنوز مدیری برای فروشگاه‌ها تعریف نشده است.', textAlign: TextAlign.center),
                    ),
                  ..._storeManagers.asMap().entries.map((entry) {
                    final index = entry.key;
                    final manager = entry.value;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(child: Icon(Icons.store)),
                      title: Text(manager['name'].toString()),
                      subtitle: Text('${manager['storeName']} • شناسه: ${manager['storeId']}\n${manager['phone']} • ${(manager['permissions'] as List? ?? []).length} دسترسی'),
                      isThreeLine: true,
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'toggle') _toggleStoreManager(index, manager['enabled'] != true);
                          if (value == 'delete') _removeStoreManager(index);
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(value: 'toggle', child: Text(manager['enabled'] == true ? 'غیرفعال‌کردن' : 'فعال‌کردن')),
                          const PopupMenuItem(value: 'delete', child: Text('حذف مدیر')),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height:10),
          Container(
            padding:const EdgeInsets.all(12),
            decoration:BoxDecoration(color:colors.tertiaryContainer,borderRadius:BorderRadius.circular(14)),
            child:const Text('نسخه فعلی تنظیمات را روی همین دستگاه ذخیره می‌کند. اعمال واقعی سطح دسترسی و جلوگیری از دسترسی غیرمجاز باید با احراز هویت و مجوزهای سمت سرور انجام شود.',style:TextStyle(fontSize:12)),
          ),
          const SizedBox(height:12),
          ...groups.entries.map((entry)=>Card(child:ExpansionTile(
            initiallyExpanded:true,
            leading:Icon(Icons.folder_open_outlined,color:colors.primary),
            title:Text(entry.key,style:const TextStyle(fontWeight:FontWeight.bold)),
            subtitle:Text(entry.value.where(active.contains).length.toString()+' از '+entry.value.length.toString()+' فعال'),
            children:entry.value.map((permission){
              final enabled=active.contains(permission);
              return SwitchListTile(
                dense:true,
                value:enabled,
                title:Text(permission,style:const TextStyle(fontSize:14)),
                secondary:Icon(enabled?Icons.toggle_on:Icons.toggle_off,color:enabled?Colors.green:colors.outline),
                onChanged:(value)=>_togglePermission(permission,value),
              );
            }).toList(),
          ))),
        ]),
      ),
    );
  }
}

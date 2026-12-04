import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _permissionGroups = <String, List<String>>{
  'مدیریت کاربران': ['مشاهده کاربران','جست‌وجوی کاربران','اخطار به کاربران','مسدودسازی کاربران','رفع مسدودی کاربران','رسیدگی به اعتراض کاربران'],
  'فروشگاه‌ها و خدمات': ['مشاهده فروشگاه‌ها','تأیید کسب‌وکارها','ویرایش اطلاعات کسب‌وکار','تعلیق کسب‌وکار','مدیریت دسته‌بندی‌ها و شهرها'],
  'بازار و سفارش‌ها': ['مشاهده سفارش‌ها','ویرایش وضعیت سفارش','مشاهده آدرس مبدأ و مقصد','مشاهده اطلاعات تحویل','مدیریت لغو و اختلاف سفارش'],
  'مالی و پرداخت': ['مشاهده تراکنش‌ها','مشاهده گزارش درآمد','مدیریت بازپرداخت وجه','مدیریت تسویه‌حساب','مشاهده سهم فروشنده و حمل‌کننده'],
  'پیام‌ها و پشتیبانی': ['مشاهده پیام‌های مرتبط با سفارش','رسیدگی به درخواست پشتیبانی','مشاهده شکایت‌ها','ارسال اطلاعیه عمومی'],
  'تبلیغات و اشتراک‌ها': ['مدیریت تبلیغات','تعیین تعرفه تبلیغات','مدیریت اشتراک‌ها و امکانات پولی'],
  'نظارت و امنیت': ['بررسی گزارش تخلف','مدیریت محتوای گزارش‌شده','مشاهده تاریخچه اقدامات مدیران','مشاهده گزارش امنیتی'],
  'گزارش‌ها و تنظیمات': ['مشاهده آمار کلی','دریافت گزارش‌ها','مدیریت تنظیمات عمومی'],
};

class IranaAdminAccessPage extends StatefulWidget {
  const IranaAdminAccessPage({super.key});
  @override
  State<IranaAdminAccessPage> createState() => _IranaAdminAccessPageState();
}

class _IranaAdminAccessPageState extends State<IranaAdminAccessPage> {
  static const _storageKey = 'irana_admin_access_v1';
  final List<Map<String, dynamic>> _admins = [];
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
    if (raw != null) {
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        for (final item in (data['admins'] as List? ?? const [])) {
          _admins.add(Map<String, dynamic>.from(item as Map));
        }
        final custom = Map<String, dynamic>.from(data['custom'] as Map? ?? {});
        custom.forEach((key, value) { _customPermissions[key] = List<String>.from(value as List); });
      } catch (_) { _admins.clear(); _customPermissions.clear(); }
    }
    if (_admins.isEmpty) {
      _admins.add({'name':'مدیر نمونه','role':'مدیر پشتیبانی','enabled':true,'permissions':['مشاهده کاربران','رسیدگی به درخواست پشتیبانی']});
    }
    if (mounted) setState(() => _loading = false);
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode({'admins':_admins,'custom':_customPermissions}));
  }

  Future<void> _addAdmin() async {
    final name = TextEditingController();
    final role = TextEditingController();
    final result = await showDialog<List<String>>(context: context, builder: (context) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: const Text('افزودن مدیر جدید'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: name, decoration: const InputDecoration(labelText:'نام مدیر')),
          const SizedBox(height:10),
          TextField(controller: role, decoration: const InputDecoration(labelText:'سمت یا واحد')),
        ]),
        actions: [
          TextButton(onPressed:()=>Navigator.pop(context), child:const Text('انصراف')),
          FilledButton(onPressed:(){
            if(name.text.trim().isEmpty || role.text.trim().isEmpty) return;
            Navigator.pop(context,[name.text.trim(),role.text.trim()]);
          }, child:const Text('ایجاد مدیر')),
        ],
      ),
    ));
    name.dispose(); role.dispose();
    if(result==null) return;
    setState(() {
      _admins.add({'name':result[0],'role':result[1],'enabled':true,'permissions':<String>[]});
      _selectedAdmin=_admins.length-1;
    });
    await _save();
  }

  Future<void> _addPermission() async {
    final group = TextEditingController();
    final permission = TextEditingController();
    final result = await showDialog<List<String>>(context:context,builder:(context)=>Directionality(
      textDirection:TextDirection.rtl,
      child:AlertDialog(
        title:const Text('افزودن گزینه دسترسی'),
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
    setState(() {\n      _admins.removeAt(_selectedAdmin);\n      _selectedAdmin = 0;\n    });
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
        appBar:AppBar(title:const Text('مدیریت دسترسی مدیران'),actions:[
          IconButton(tooltip:'افزودن مدیر',onPressed:_addAdmin,icon:const Icon(Icons.person_add_alt_1)),
        ]),
        floatingActionButton:FloatingActionButton.extended(onPressed:_addPermission,icon:const Icon(Icons.add),label:const Text('افزودن دسترسی')),
        body:ListView(padding:const EdgeInsets.fromLTRB(14,8,14,100),children:[
          Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Row(children:[
              Icon(Icons.admin_panel_settings,color:colors.primary,size:28),
              const SizedBox(width:8),
              const Expanded(child:Text('فهرست مدیران',style:TextStyle(fontWeight:FontWeight.bold,fontSize:17))),
              Text(_admins.length.toString()+' مدیر',style:TextStyle(color:colors.secondary)),
            ]),
            const SizedBox(height:12),
            DropdownButtonFormField<int>(
              value:_selectedAdmin,
              decoration:const InputDecoration(labelText:'انتخاب مدیر'),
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
          const SizedBox(height:10),
          Container(
            padding:const EdgeInsets.all(12),
            decoration:BoxDecoration(color:colors.tertiaryContainer,borderRadius:BorderRadius.circular(14)),
            child:const Text('این صفحه فعلاً نمونه محلی است. تغییرات روی همین دستگاه ذخیره می‌شوند و هنوز مجوز واقعی سرور را تغییر نمی‌دهند.',style:TextStyle(fontSize:12)),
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

import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

class StoreBackend {
 static SupabaseClient get client => Supabase.instance.client;
 static bool get configured => const String.fromEnvironment('SUPABASE_URL').isNotEmpty && const String.fromEnvironment('SUPABASE_ANON_KEY').isNotEmpty;
 static Future<List<Map<String,dynamic>>> products() async =>
   List<Map<String,dynamic>>.from(await client.from('products').select().order('created_at', ascending:false));
 static Future<void> save(Map<String,dynamic> item) async {
   if (item['id'] == null) { await client.from('products').insert(item); }
   else { final id=item.remove('id'); await client.from('products').update(item).eq('id',id); }
 }
 static Future<void> remove(String id) async => client.from('products').delete().eq('id',id);
 static Future<String> upload(Uint8List bytes,String extension) async {
   final path='${DateTime.now().microsecondsSinceEpoch}.$extension';
   await client.storage.from('product-images').uploadBinary(path,bytes,fileOptions: FileOptions(contentType: extension=='png'?'image/png':extension=='webp'?'image/webp':'image/jpeg'));
   return client.storage.from('product-images').getPublicUrl(path);
 }
 static Future<bool> isAdmin() async {
   final uid=client.auth.currentUser?.id;
   if(uid==null) return false;
   final rows=await client.from('store_admins').select('user_id').eq('user_id',uid).limit(1);
   return rows.isNotEmpty;
 }
}

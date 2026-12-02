import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'store_backend.dart';

class AdminPage extends StatefulWidget {
 const AdminPage({super.key});
 @override State<AdminPage> createState()=>_AdminPageState();
}
class _AdminPageState extends State<AdminPage> {
 final email=TextEditingController(), password=TextEditingController();
 List<Map<String,dynamic>> items=[];
 bool authorized=false, busy=false;
 String? error;
 @override void initState(){super.initState();refresh();}
 Future<void> refresh() async {
  if(!StoreBackend.configured)return;
  try {
   authorized=await StoreBackend.isAdmin();
   if(authorized) items=await StoreBackend.products();
   if(mounted)setState((){});
  }catch(e){if(mounted)setState(()=>error='$e');}
 }
 Future<void> login() async {
  setState(()=>busy=true);
  try {
   await StoreBackend.client.auth.signInWithPassword(email:email.text.trim(),password:password.text);
   await refresh();
   if(!authorized)throw Exception('This account is not an authorised store administrator.');
  }catch(e){setState(()=>error='$e');}
  finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> edit([Map<String,dynamic>? existing]) async {
  final model=TextEditingController(text:existing?['model']??'');
  final storage=TextEditingController(text:existing?['storage']??'128GB');
  final colour=TextEditingController(text:existing?['colour']??'Black');
  final price=TextEditingController(text:existing?['price']?.toString()??'');
  final battery=TextEditingController(text:existing?['battery_health']?.toString()??'');
  String range=existing?['range']??'Popular', condition=existing?['condition']??'Pre-owned';
  bool inStock=existing?['in_stock']??true;
  String? imageUrl=existing?['image_url'];
  if(!mounted)return;
  await showDialog(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,update)=>AlertDialog(
   title:Text(existing==null?'Add iPhone':'Edit iPhone'),scrollable:true,
   content:SizedBox(width:420,child:Column(mainAxisSize:MainAxisSize.min,children:[
    TextField(controller:model,decoration:const InputDecoration(labelText:'Phone model')),
    TextField(controller:storage,decoration:const InputDecoration(labelText:'Storage (e.g. 256GB)')),
    TextField(controller:colour,decoration:const InputDecoration(labelText:'Colour')),
    TextField(controller:price,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Price (R)')),
    DropdownButtonFormField<String>(initialValue:range,items:['Premium','Popular','Affordable'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>update(()=>range=v!)),
    DropdownButtonFormField<String>(initialValue:condition,items:['To confirm','Brand New','Pre-owned'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>update(()=>condition=v!)),
    if(condition=='Pre-owned')TextField(controller:battery,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Battery health (%)')),
    SwitchListTile(title:const Text('In Stock'),value:inStock,onChanged:(v)=>update(()=>inStock=v)),
    if(imageUrl!=null)Image.network(imageUrl!,height:110,errorBuilder:(_,__,___)=>const Text('Image unavailable')),
    OutlinedButton.icon(icon:const Icon(Icons.upload),label:const Text('Upload product picture'),onPressed:()async{
      try{
       final image=await ImagePicker().pickImage(source:ImageSource.gallery,maxWidth:1600,imageQuality:85);
       if(image==null)return;
       final ext=image.name.split('.').last.toLowerCase();
       if(!['jpg','jpeg','png','webp'].contains(ext))throw Exception('Use JPG, PNG or WebP');
       final url=await StoreBackend.upload(await image.readAsBytes(),ext);
       update(()=>imageUrl=url);
      }catch(e){if(ctx.mounted)ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content:Text('$e')));}
    }),
   ])),
   actions:[
    TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),
    FilledButton(onPressed:()async{
      if(model.text.trim().isEmpty || (price.text.trim().isNotEmpty && double.tryParse(price.text)==null)){ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content:Text('Model is required; price must be a number if provided')));return;}
      try{
       await StoreBackend.save({
        if(existing!=null)'id':existing['id'],
        'model':model.text.trim(),'range':range,'storage':storage.text.trim(),'colour':colour.text.trim(),
        'condition':condition,'battery_health':condition=='Pre-owned'?int.tryParse(battery.text):null,
        'price':price.text.trim().isEmpty?null:double.parse(price.text),'in_stock':inStock,'image_url':imageUrl
       });
       if(ctx.mounted)Navigator.pop(ctx);
       await refresh();
      }catch(e){if(ctx.mounted)ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content:Text('Save failed: $e')));}
    },child:const Text('Save')),
   ],
  )));
 }
 Future<void> delete(Map<String,dynamic> item)async{
  final confirmed=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Remove product?'),content:Text('Remove ${item['model']} from the public catalogue?'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Remove'))]));
  if(confirmed!=true)return;
  try{await StoreBackend.remove(item['id'].toString());await refresh();}
  catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$e')));}
 }
 @override Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:const Text('iDeal Mobile SA • Admin'),actions:[if(authorized)IconButton(tooltip:'Sign out',onPressed:()async{await StoreBackend.client.auth.signOut();setState(()=>authorized=false);},icon:const Icon(Icons.logout))]),
  body:!StoreBackend.configured?const Center(child:Padding(padding:EdgeInsets.all(24),child:Text('Connect a dedicated Supabase project using SUPABASE_URL and SUPABASE_ANON_KEY to enable secure inventory management.')))
   :!authorized?Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:400),child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
    const Icon(Icons.admin_panel_settings,size:55),const SizedBox(height:12),const Text('Administrator sign in',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
    TextField(controller:email,decoration:const InputDecoration(labelText:'Email')),
    TextField(controller:password,obscureText:true,decoration:const InputDecoration(labelText:'Password')),
    if(error!=null)Text(error!,style:const TextStyle(color:Colors.red)),
    const SizedBox(height:16),FilledButton(onPressed:busy?null:login,child:const Text('Sign in')),
   ]))))
   :Column(children:[
    Padding(padding:const EdgeInsets.all(16),child:Row(children:[const Expanded(child:Text('Manage inventory',style:TextStyle(fontSize:23,fontWeight:FontWeight.bold))),FilledButton.icon(onPressed:()=>edit(),icon:const Icon(Icons.add),label:const Text('Add item'))])),
    Expanded(child:ListView.builder(itemCount:items.length,itemBuilder:(ctx,i){final p=items[i];return ListTile(
      leading:p['image_url']!=null?Image.network(p['image_url'],width:54,height:54,fit:BoxFit.contain,errorBuilder:(_,__,___)=>const Icon(Icons.phone_iphone)):const Icon(Icons.phone_iphone),
      title:Text('${p['model']} • ${p['storage']}'),
      subtitle:Text('R ${p['price']} • ${p['condition']} • ${p['in_stock']==true?'In Stock':'Sold Out'}'),
      trailing:Wrap(children:[IconButton(icon:const Icon(Icons.edit),onPressed:()=>edit(p)),IconButton(icon:const Icon(Icons.delete_outline),onPressed:()=>delete(p))]),
    );})),
   ])
 );
}

import '../widgets/press_motion.dart';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository.dart';
import '../widgets/collection_card.dart';
import '../widgets/collection_dialog.dart';

const gap=SizedBox(height:18);
class Loading extends StatelessWidget{
  const Loading({super.key});
  @override
  Widget build(BuildContext context)=>const Scaffold(body:Center(child:CircularProgressIndicator()));
}

void message(BuildContext context,String text){
  ScaffoldMessenger.of(context)..hideCurrentSnackBar()..showSnackBar(SnackBar(content:Text(text)));
}

class Sheet extends StatelessWidget{
  final String title;
  final List<Widget> children,actions;
  final PreferredSizeWidget? nav;
  final Widget? footer;
  const Sheet(this.title,this.children,{this.actions=const [],this.nav,this.footer,super.key});
  @override
  Widget build(BuildContext context)=>Scaffold(
    bottomNavigationBar:footer,
    appBar:AppBar(bottom:nav,title:const Text('folio.'),actions:actions,backgroundColor:Colors.white),
    body:Align(alignment:Alignment.topCenter,child:ConstrainedBox(
      constraints:const BoxConstraints(maxWidth:1040),child:ListView(
        padding:const EdgeInsets.symmetric(horizontal:20,vertical:32),
        children:[if(title.isNotEmpty)...[Text(title,style:Theme.of(context).textTheme.headlineMedium),gap],...children]))));
}

Widget tiles(List<Widget> items,{double width=230})=>LayoutBuilder(builder:(_,box){
  final count=(box.maxWidth/width).floor().clamp(1,4);
  return Wrap(spacing:16,runSpacing:20,children:[
    for(final item in items)SizedBox(width:(box.maxWidth-16*(count-1))/count,child:item)
  ]);
});

Widget photo(Uint8List bytes)=>ClipRRect(borderRadius:BorderRadius.circular(16),child:Image.memory(bytes,fit:BoxFit.cover));
void zoom(BuildContext context,Uint8List bytes){
  showDialog<void>(context:context,builder:(ctx)=>Dialog.fullscreen(
    backgroundColor:Colors.black,child:SafeArea(child:Stack(children:[
      Positioned.fill(child:InteractiveViewer(maxScale:6,child:Image.memory(bytes,fit:BoxFit.contain))),
      Positioned(top:8,right:8,child:PressMotion(IconButton.filled(tooltip:'Закрыть',onPressed:()=>Navigator.pop(ctx),icon:const Icon(Icons.close))))
    ]))));
}

Widget addTile(VoidCallback? onTap) => AspectRatio(
  aspectRatio: 1.28,
  child: PressMotion(Material(
    color: const Color(0xffe9e9ed),
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: Tooltip(message:'Добавить работу',child:InkWell(
      onTap:onTap,
      hoverColor:const Color(0xffdedee4),
      child:const Center(child:Icon(Icons.add_rounded,size:40,color:Color(0xff85858c))),
    )),
  )),
);

Future<void> pickWorks(Repository repo, {void Function(String)? added}) async {
  final files = await FilePicker.platform.pickFiles(type:FileType.custom,
    allowedExtensions:['jpg','jpeg','png'],withData:true,allowMultiple:true);
  if(files==null)return;
  for(final file in files.files){
    final bytes=file.bytes;
    if(bytes==null)throw const FormatException('Не удалось прочитать файл');
    await repo.upload(bytes);
    added?.call(repo.works.keys.last);
  }
}

class ProjectsScreen extends StatefulWidget{
  const ProjectsScreen({super.key});
  @override
  State<ProjectsScreen> createState()=>_ProjectsScreenState();
}
class _ProjectsScreenState extends State<ProjectsScreen>{
  late final desk=context.read<DeskCubit>();
  Repository get repo=>desk.repo;
  int tab=0;
  bool failed=false;
  @override
  void initState(){super.initState();load();}
  Future<void> load()async{
    try{await desk.run(repo.load);}catch(e){if(mounted)setState(()=>failed=true);}
  }
  Future<void> perform(Future<void> Function() task)async{
    try{await desk.run(task);}catch(e){
      if(mounted)message(context,e is FormatException?e.message:'Не удалось сохранить. Проверьте сеть и права Firestore.');
    }
  }
  void upload()=>perform(()=>pickWorks(repo));
  Future<void> edit([Project? existing])async{
    final p=existing??await showDialog<Project>(context:context,builder:(_)=>const CollectionDialog());
    if(!mounted||p==null)return;
    final destination=await Navigator.push<int>(context,MaterialPageRoute(builder:(_)=>Editor(desk,p)));
    if(mounted && destination!=null)setState(()=>tab=destination);
  }
  Future<void> profile()async{
    var name=repo.name,contact=repo.contact,about=repo.about;
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('Профиль автора'),scrollable:true,
      content:SizedBox(width:380,child:Column(mainAxisSize:MainAxisSize.min,children:[
        TextFormField(initialValue:name,onChanged:(v)=>name=v.trim(),decoration:const InputDecoration(labelText:'Имя или псевдоним')),
        gap,TextFormField(
          initialValue:about, minLines:2, maxLines:4, maxLength:300,
          onChanged:(v)=>about=v.trim(),
          decoration:const InputDecoration(labelText:'О себе',alignLabelWithHint:true,
            hintText:'Например, рисую книжные иллюстрации и обложки'),
        ),
        gap,TextFormField(initialValue:contact,onChanged:(v)=>contact=v.trim(),decoration:const InputDecoration(labelText:'Контакт для заказчика')),
        gap,const Text('Имя, описание и контакт увидят все, у кого есть ссылка. Для уже опубликованных подборок нажмите «Обновить публикацию» в каждой из них.')
      ])),actions:[PressMotion(TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Отмена'))),
      PressMotion(FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Сохранить')))]));
    if(ok==true&&mounted)await perform(()=>repo.profile(name,contact,about));
  }
  @override
  Widget build(BuildContext context)=>BlocBuilder<DeskCubit,int>(builder:(context,state){
    if(state.isOdd)return const Loading();
    if(failed)return Sheet('Не удалось открыть архив',[
      PressMotion(FilledButton(onPressed:(){setState(()=>failed=false);load();},child:const Text('Повторить')))]);
    return Sheet('',[
      if(!repo.cloud)...[const Text('Демо в памяти вкладки. После обновления работы исчезнут.'),gap],
      Wrap(alignment:WrapAlignment.spaceBetween,crossAxisAlignment:WrapCrossAlignment.center,
        runSpacing:12,spacing:16,children:[
        Text(tab==0?'Подборки':'Личный архив',style:Theme.of(context).textTheme.headlineMedium),
        if(tab==0) PressMotion(FilledButton.icon(onPressed:()=>edit(),
          icon:const Icon(Icons.create_new_folder_outlined),label:const Text('Создать подборку')))
        else PressMotion(FilledButton.icon(onPressed:upload,
          icon:const Icon(Icons.file_upload_outlined),label:const Text('Добавить работы'))),
      ]),gap,
      if(tab==0)...[
        if(repo.projects.isEmpty)
          Card(elevation:0,color:const Color(0xffeeeeF1),margin:EdgeInsets.zero,
            child:Padding(padding:const EdgeInsets.symmetric(vertical:44,horizontal:20),
              child:Column(children:[
                const Icon(Icons.collections_outlined,size:38),gap,
                Text('У вас пока нет подборок',style:Theme.of(context).textTheme.titleMedium),
                const SizedBox(height:8),
                const Text('Выберите работы из архива или загрузите их прямо в новую подборку.',textAlign:TextAlign.center),
              ]))),
        tiles([for(final p in repo.projects.values.toList().reversed)
          InkWell(onTap:()=>edit(p),child:CollectionCard(project:p,
            photo:photo(repo.works[p.ids.first]!)))],width:290)
      ]else ...[
        const Text('JPG или PNG до 10 МБ. Можно выбрать несколько файлов.'),gap,
        tiles([
          for(final bytes in repo.works.values.toList().reversed)
            InkWell(onTap:()=>zoom(context,bytes),child:AspectRatio(aspectRatio:1.28,child:photo(bytes))),
          for(int i=0;i<(8-repo.works.length).clamp(1,8);i++)addTile(upload)
        ],width:160)
      ]
    ],nav:PreferredSize(preferredSize:const Size.fromHeight(50),child:Row(
      mainAxisAlignment:MainAxisAlignment.center,children:[
        for(int i=0;i<2;i++) Semantics(selected:tab==i,child:InkWell(
          onTap:()=>setState(()=>tab=i),
          child:AnimatedContainer(duration:const Duration(milliseconds:190),
            padding:const EdgeInsets.symmetric(horizontal:16,vertical:12),
            decoration:BoxDecoration(border:Border(bottom:BorderSide(width:2,
              color:tab==i?Colors.black:Colors.transparent))),
            child:Text(i==0?'Мои проекты':'Мои работы',style:TextStyle(
              color:tab==i?Colors.black:Colors.grey.shade600,fontWeight:FontWeight.w600)),
          )))
      ])),actions:[
      PressMotion(TextButton.icon(onPressed:profile,icon:const Icon(Icons.person_outline),label:const Text("Профиль"))),
      if(repo.cloud)PressMotion(IconButton(tooltip:'Выйти',onPressed:()=>perform(repo.logout),icon:const Icon(Icons.logout)))
    ]);
  });
}

class Editor extends StatefulWidget{
  final DeskCubit desk;
  final Project project;
  const Editor(this.desk,this.project,{super.key});
  @override
  State<Editor> createState()=>_EditorState();
}
class _EditorState extends State<Editor>{
  Repository get repo=>widget.desk.repo;
  late final id=widget.project.id.isEmpty?repo.newId():widget.project.id;
  late final selected=[...widget.project.ids];
  late String title=widget.project.title,description=widget.project.description;
  bool busy=false;
  Project project(bool publish)=>Project(id:id,title:title.trim(),description:description.trim(),ids:List.of(selected),published:publish);
  bool valid(){
    if(title.trim().isNotEmpty&&selected.isNotEmpty)return true;
    message(context,'Введите название и выберите хотя бы одну работу');return false;
  }
  Future<void> save(bool publish)async{
    if(!valid())return;
    setState(()=>busy=true);
    try{
      await widget.desk.run(()=>repo.save(project(publish)));
      if(!mounted)return;
      if(publish){
        message(context,repo.cloud?'Опубликовано. Ссылка доступна ниже.':'Подборка сохранена в демо');
      }else{Navigator.pop(context,0);}
    }catch(e){if(mounted)message(context,e is FormatException?e.message:'Не удалось сохранить. Проверьте сеть и правила Firestore.');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> add()async{
    setState(()=>busy=true);
    try{
      await widget.desk.run(()=>pickWorks(repo,added:(key){
        if(selected.length<12)selected.add(key);
      }));
      if(mounted&&selected.length==12)message(context,'В подборке максимум 12 работ. Остальные доступны в архиве.');
    }catch(e){
      if(mounted)message(context,e is FormatException?e.message:'Не удалось загрузить все работы');
    }finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> leave(int destination)async{
    final original=repo.projects[id];
    if(original==null || original.title!=title.trim() || original.description!=description.trim() ||
        original.ids.join(',')!=selected.join(',')){
      final discard=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
        title:const Text('Закрыть без сохранения?'),
        content:const Text('Изменения подборки пропадут. Загруженные работы останутся в архиве.'),
        actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Остаться')),
          FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Закрыть'))]));
      if(discard!=true||!mounted)return;
    }
    Navigator.pop(context,destination);
  }
  void preview(){
    if(!valid())return;
    final album=Album(project(false),repo.name,repo.contact,repo.about,[for(final key in selected)repo.works[key]!]);
    Navigator.push<void>(context,MaterialPageRoute(builder:(_)=>Gallery(album,preview:true)));
  }
  @override
  Widget build(BuildContext context){
    final published=repo.projects[id]?.published==true;
    final link=Uri.base.replace(queryParameters:{'p':id},fragment:'').toString().replaceFirst(RegExp(r'#$'),'');
    return PopScope(canPop:!busy,child:Sheet('Подборка',[
      TextFormField(initialValue:title,onChanged:(v)=>title=v,decoration:const InputDecoration(labelText:'Название')),
      gap,TextFormField(initialValue:description,onChanged:(v)=>description=v,maxLines:2,decoration:const InputDecoration(labelText:'Описание')),
      gap,Text('Выбрано работ: ${selected.length} из 12. Первая станет обложкой.'),gap,
      tiles([
        for(int i=0;i<(4-repo.works.length).clamp(1,4);i++)addTile(busy?null:add),
        for(final entry in repo.works.entries)
        InkWell(onTap:busy?null:()=>setState((){
          if(!selected.remove(entry.key)&&selected.length<12)selected.add(entry.key);
        }),child:AspectRatio(aspectRatio:1.28,child:Stack(fit:StackFit.expand,children:[
          photo(entry.value),if(selected.contains(entry.key))
          Positioned(right:8,top:8,child:CircleAvatar(backgroundColor:Colors.black,foregroundColor:Colors.white,
            child:Text('${selected.indexOf(entry.key)+1}')))
        ])))],width:175),gap,
      if(published&&repo.cloud)...[gap,const Text('Ссылка на последнюю опубликованную версию'),SelectableText(link),
        Align(alignment:Alignment.centerLeft,child:PressMotion(TextButton.icon(icon:const Icon(Icons.copy),label:const Text('Скопировать ссылку'),onPressed:()async{
          try{await Clipboard.setData(ClipboardData(text:link));if(context.mounted)message(context,'Ссылка скопирована');}
          catch(e){if(context.mounted)message(context,'Выделите ссылку и скопируйте вручную');}
        })))]
    ],actions:[
      TextButton(onPressed:busy?null:()=>leave(0),child:const Text('Проекты')),
      TextButton(onPressed:busy?null:()=>leave(1),child:const Text('Работы')),
    ],footer:Material(color:Colors.white,child:SafeArea(top:false,child:Padding(
      padding:const EdgeInsets.all(12),child:busy?const LinearProgressIndicator():Wrap(alignment:WrapAlignment.center,spacing:10,runSpacing:10,children:[
        PressMotion(OutlinedButton(onPressed:preview,child:const Text('Предпросмотр'))),
        PressMotion(TextButton(onPressed:()=>save(false),child:Text(published?'Снять с публикации':'Сохранить черновик'))),
        PressMotion(FilledButton(onPressed:()=>save(true),child:Text(repo.cloud?(published?'Обновить публикацию':'Опубликовать'):'Сохранить в демо')))
      ])
    )))));
  }
}

class Guest extends StatefulWidget{
  final Repository repo;
  final String id;
  const Guest(this.repo,this.id,{super.key});
  @override
  State<Guest> createState()=>_GuestState();
}
class _GuestState extends State<Guest>{
  late final album=widget.repo.open(widget.id);
  @override
  Widget build(BuildContext context)=>FutureBuilder<Album?>(future:album,builder:(context,s){
    if(s.connectionState!=ConnectionState.done)return const Loading();
    if(s.data==null)return const Sheet('Подборка недоступна',[Text('Проверьте ссылку и подключение к сети. Возможно, автор снял публикацию.')]);
    return Gallery(s.data!);
  });
}

class Gallery extends StatefulWidget {
  final Album album;
  final bool preview;
  const Gallery(this.album,{this.preview=false,super.key});
  @override
  State<Gallery> createState()=>_GalleryState();
}

class _GalleryState extends State<Gallery> {
  int index=0;
  final pages=PageController();
  final thumbs=ScrollController();

  @override
  void dispose(){
    pages.dispose();
    thumbs.dispose();
    super.dispose();
  }

  void select(int i){
    if(MediaQuery.disableAnimationsOf(context)){
      pages.jumpToPage(i);
    }else{
      pages.animateToPage(i,duration:const Duration(milliseconds:260),curve:Curves.easeOutCubic);
    }
  }

  void changed(int i){
    setState(()=>index=i);
    if(thumbs.hasClients){
      final pos=thumbs.position;
      final offset=(i*76+38-pos.viewportDimension/2).clamp(0.0,pos.maxScrollExtent).toDouble();
      thumbs.animateTo(offset,duration:const Duration(milliseconds:200),curve:Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context){
    final a=widget.album;
    final images=a.pictures;
    final text=Theme.of(context).textTheme;
    final height=(MediaQuery.sizeOf(context).height*.49).clamp(220.0,540.0).toDouble();
    return Scaffold(
      backgroundColor:Colors.white,
      appBar:AppBar(backgroundColor:Colors.white,automaticallyImplyLeading:false,
        title:const Text('folio.'),actions:[
          if(widget.preview) PressMotion(TextButton.icon(
            onPressed:()=>Navigator.pop(context),
            icon:const Icon(Icons.edit_outlined,size:18),label:const Text('К редактированию')))
        ]),
      body:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:980),
        child:ListView(padding:const EdgeInsets.fromLTRB(20,16,20,36),children:[
          Text(a.project.title,textAlign:TextAlign.center,style:text.headlineMedium),
          if(a.project.description.isNotEmpty)Padding(padding:const EdgeInsets.only(top:8),
            child:Text(a.project.description,textAlign:TextAlign.center,style:text.bodyMedium)),
          gap,
          Container(height:height,clipBehavior:Clip.antiAlias,
            decoration:BoxDecoration(color:const Color(0xfff5f5f6),borderRadius:BorderRadius.circular(22)),
            child:Stack(fit:StackFit.expand,children:[
              PageView.builder(controller:pages,itemCount:images.length,onPageChanged:changed,
                itemBuilder:(context,i)=>InkWell(onTap:()=>zoom(context,images[i]),
                  child:Padding(padding:const EdgeInsets.all(14),
                    child:Image.memory(images[i],fit:BoxFit.scaleDown,filterQuality:FilterQuality.high)))),
              Positioned(right:8,top:8,child:IconButton.filledTonal(
                tooltip:'На весь экран',onPressed:()=>zoom(context,images[index]),
                icon:const Icon(Icons.fullscreen_rounded))),
            ])),
          if(images.length>1)...[
            Row(mainAxisAlignment:MainAxisAlignment.center,children:[
              IconButton(tooltip:'Предыдущая работа',onPressed:index>0?()=>select(index-1):null,
                icon:const Icon(Icons.chevron_left_rounded)),
              Text('${index+1} / ${images.length}'),
              IconButton(tooltip:'Следующая работа',onPressed:index+1<images.length?()=>select(index+1):null,
                icon:const Icon(Icons.chevron_right_rounded)),
            ]),
            SizedBox(height:64,child:Center(child:ListView.builder(
              controller:thumbs,scrollDirection:Axis.horizontal,shrinkWrap:true,itemCount:images.length,
              itemExtent:76,itemBuilder:(context,i)=>Semantics(selected:index==i,label:'Работа ${i+1}',
                child:InkWell(onTap:()=>select(i),child:AnimatedContainer(
                  duration:const Duration(milliseconds:160),margin:const EdgeInsets.symmetric(horizontal:3),
                  padding:const EdgeInsets.all(3),decoration:BoxDecoration(
                    borderRadius:BorderRadius.circular(18),
                    border:Border.all(width:2,color:index==i?Colors.black:Colors.transparent)),
                  child:photo(images[i]))))))),
          ],
          if([a.author,a.about,a.contact].any((v)=>v.isNotEmpty))...[
            gap,const Divider(color:Color(0xffededee)),gap,
            if(a.author.isNotEmpty)SelectableText(a.author,textAlign:TextAlign.center,style:text.titleMedium),
            for(final value in [a.about,a.contact])if(value.isNotEmpty)
              Padding(padding:const EdgeInsets.only(top:6),child:SelectableText(value,textAlign:TextAlign.center)),
          ]
        ]))));
  }
}

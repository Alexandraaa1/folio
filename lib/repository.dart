import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image/image.dart' as img;
import 'models/portfolio_collection.dart';

typedef Project = PortfolioCollection;
typedef Data = Map<String,dynamic>;

class Album {
  final Project project;
  final String author, contact, about;
  final List<Uint8List> pictures;
  Album(this.project,this.author,this.contact,this.about,this.pictures);
}

class Repository {
  final bool cloud;
  Repository(this.cloud);
  static Future<Repository> start() async {
    const id = String.fromEnvironment('PROJECT_ID');
    if(id.isEmpty) return Repository(false);
    await Firebase.initializeApp(options: const FirebaseOptions(
      projectId:id, apiKey:String.fromEnvironment('API_KEY'),
      appId:String.fromEnvironment('APP_ID'),
      messagingSenderId:String.fromEnvironment('SENDER_ID')));
    return Repository(true);
  }

  FirebaseAuth get auth => FirebaseAuth.instance;
  FirebaseFirestore get db => FirebaseFirestore.instance;
  String? get user => cloud ? auth.currentUser?.uid : 'local';
  DocumentReference<Data> get root => db.collection('authors').doc(user!);
  Stream<String?> get sessions => cloud ? auth.authStateChanges().map((u)=>u?.uid) : Stream.value('local');
  Future<void> login(String email,String password,bool register) async {
    if(register){
      await auth.createUserWithEmailAndPassword(email:email,password:password);
    }else{
      await auth.signInWithEmailAndPassword(email:email,password:password);
    }
  }
  Future<void> logout() async {
    await auth.signOut();
    clear();
  }
  String name='',contact='',about='';
  final works=<String,Uint8List>{};
  final projects=<String,Project>{};
  final localAlbums=<String,Album>{};
  void clear(){works.clear(); projects.clear(); name='';contact='';about='';}
  Project decode(String id,Data d)=>Project(id:id,title:d['title'],description:d['description'],
    ids:List<String>.from(d['ids']),published:d['published']);
  Future<void> load() async {
    if(!cloud)return;
    final ref=root;
    final profile=(await ref.get()).data();
    final photos=await ref.collection('works').get();
    final items=await ref.collection('projects').get();
    if(user!=ref.id)return;
    clear();
    name=profile?['name']??'';
    about=profile?['about']??'';
    contact=profile?['contact']??'';
    for(final doc in photos.docs){works[doc.id]=(doc['photo'] as Blob).bytes;}
    for(final doc in items.docs){projects[doc.id]=decode(doc.id,doc.data());}
  }
  Future<void> profile(String n,String c,[String bio='']) async {
    if(cloud)await root.set({'name':n,'contact':c,'about':bio});
    name=n;contact=c;about=bio;
  }
  String newId()=>cloud?root.collection('projects').doc().id:DateTime.now().microsecondsSinceEpoch.toString();
  Future<void> upload(Uint8List bytes) async {
    if(bytes.length>10000000)throw const FormatException('Выберите файл до 10 МБ');
    final source=img.decodeImage(bytes);
    if(source==null)throw const FormatException('Не удалось прочитать изображение');
    var image=img.bakeOrientation(source);
    if(image.width>1600||image.height>1600){
      image=image.width>image.height?img.copyResize(image,width:1600):img.copyResize(image,height:1600);
    }
    final canvas=img.Image(width:image.width,height:image.height);
    img.fill(canvas,color:img.ColorRgb8(255,255,255));
    img.compositeImage(canvas,image);
    var photo=img.encodeJpg(canvas,quality:88);
    if(photo.length>900000)photo=img.encodeJpg(canvas,quality:65);
    if(photo.length>900000)throw const FormatException('Уменьшите разрешение изображения');
    final id=newId();
    if(cloud)await root.collection('works').doc(id).set({'photo':Blob(photo)});
    works[id]=photo;
  }

  // Публикуем копии только выбранных работ. Архив остаётся закрытым.
  Future<void> save(Project p) async {
    if(p.ids.isEmpty||p.ids.length>12||!p.ids.every(works.containsKey)){
      throw const FormatException('Выберите от 1 до 12 работ из архива');
    }
    final album=Album(p,name,contact,about,[for(final id in p.ids)works[id]!]);
    if(cloud){
      final batch=db.batch();
      final data={'title':p.title,'description':p.description,'ids':p.ids,'published':p.published};
      batch.set(root.collection('projects').doc(p.id),data);
      final page=db.collection('pages').doc(p.id);
      final old=projects[p.id];
      if(p.published){
        if(album.pictures.fold<int>(0,(n,b)=>n+b.length)>8000000){
          throw const FormatException('Подборка больше 8 МБ. Уберите несколько работ');
        }
        batch.set(page,{...data,'owner':user!,'author':name,'contact':contact,'about':about});
        for(final id in p.ids){
          batch.set(page.collection('photos').doc(id),{'photo':Blob(works[id]!)});
        }
      }else if(old?.published==true){
        batch.delete(page);
      }
      if(old!=null&&old.published){
        for(final id in old.ids){
          if(!p.published||!p.ids.contains(id))batch.delete(page.collection('photos').doc(id));
        }
      }
      await batch.commit();
    }else if(p.published){localAlbums[p.id]=album;}else{localAlbums.remove(p.id);}
    projects[p.id]=p;
  }
  Future<Album?> open(String id) async {
    if(!cloud)return localAlbums[id];
    final page=db.collection('pages').doc(id);
    final data=(await page.get(const GetOptions(source:Source.server))).data();
    if(data==null)return null;
    final p=decode(id,data);
    final photos=await Future.wait(p.ids.map((key)async{
      final doc=await page.collection('photos').doc(key).get(const GetOptions(source:Source.server));
      return (doc['photo'] as Blob).bytes;
    }));
    return Album(p,data['author'],data['contact'],data['about']??'',photos);
  }
}

class DeskCubit extends Cubit<int>{
  final Repository repo;
  DeskCubit(this.repo):super(0);
  Future<void> run(Future<void> Function() action)async{
    if(state.isOdd)return;
    emit(state+1);
    try{await action();}finally{if(!isClosed)emit(state+1);}
  }
}

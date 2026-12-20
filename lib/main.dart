import 'widgets/press_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'repository.dart';
import 'screens/projects_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try{
    runApp(FolioApp(await Repository.start()));
  }catch(e){
    runApp(const MaterialApp(home:Scaffold(body:Center(child:Text('Проверьте конфигурацию Firebase и перезапустите приложение')))));
  }
}

class FolioApp extends StatelessWidget{
  final Repository repo;
  const FolioApp(this.repo,{super.key});
  @override
  Widget build(BuildContext context){
    final id=Uri.base.queryParameters['p'];
    return MaterialApp(title:'folio.',debugShowCheckedModeBanner:false,theme:appTheme,
      home:id!=null?Guest(repo,id):Session(repo));
  }
}

class Session extends StatefulWidget{
  final Repository repo;
  const Session(this.repo,{super.key});
  @override
  State<Session> createState()=>_SessionState();
}
class _SessionState extends State<Session>{
  late final sessions=widget.repo.sessions;
  @override
  Widget build(BuildContext context)=>StreamBuilder<String?>(
    stream:sessions,builder:(context,s){
      if(s.connectionState==ConnectionState.waiting)return const Loading();
      if(s.data==null)return Login(widget.repo);
      return BlocProvider(key:ValueKey(s.data),create:(_)=>DeskCubit(widget.repo),child:const ProjectsScreen());
    });
}

class Login extends StatefulWidget{
  final Repository repo;
  const Login(this.repo,{super.key});
  @override
  State<Login> createState()=>_LoginState();
}
class _LoginState extends State<Login>{
  bool register=false,busy=false;
  String email='',password='',error='';
  Future<void> submit()async{
    if(!email.contains('@')||password.length<6){
      setState(()=>error='Укажите почту и пароль от 6 символов');return;
    }
    setState((){busy=true;error='';});
    try{
      await widget.repo.login(email,password,register);
    }catch(e){
      if(mounted)setState(()=>error=register?'Проверьте почту и пароль. Возможно, аккаунт уже есть.':'Проверьте почту, пароль и подключение к сети.');
    }finally{if(mounted)setState(()=>busy=false);}
  }
  @override
  Widget build(BuildContext context)=>Scaffold(body:Center(child:SingleChildScrollView(
    padding:const EdgeInsets.all(24),child:SizedBox(width:360,child:Column(
      crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        Text('folio.',textAlign:TextAlign.center,style:Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height:32),
        Text(register?'Регистрация':'Вход',textAlign:TextAlign.center,style:Theme.of(context).textTheme.titleLarge),
        gap,TextField(keyboardType:TextInputType.emailAddress,onChanged:(v)=>email=v.trim(),decoration:const InputDecoration(labelText:'Почта')),
        gap,TextField(obscureText:true,onChanged:(v)=>password=v,decoration:const InputDecoration(labelText:'Пароль')),
        if(error.isNotEmpty)Text(error,style:const TextStyle(color:Colors.red)),
        gap,PressMotion(FilledButton(onPressed:busy?null:submit,child:Text(register?'Зарегистрироваться':'Войти'))),
        PressMotion(TextButton(onPressed:busy?null:()=>setState((){register=!register;error='';}),child:Text(register?'У меня уже есть аккаунт':'Создать аккаунт')))
      ])))));
}

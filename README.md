# folio.
[Открыть веб-версию folio.](https://folio-45fc6.web.app/)
Портфолио для художников и фотографов. Автор загружает работы в закрытый архив, собирает подборку и делится ссылкой. Заказчик видит только опубликованную подборку и контакты.

## Быстрый запуск на Windows

Откройте корневую папку проекта с pubspec.yaml. Нужны Flutter stable с Dart от 3.13.4 до 4.0, Chrome и интернет. В терминале выполните

    flutter doctor
    flutter pub get
    flutter run -d chrome

Без config.json приложение работает в деморежиме. Данные хранятся в памяти вкладки до перезагрузки страницы. Для входа и публикации подборок требуется Firebase.

## Подключение Firebase

1. Создайте отдельный проект в https://console.firebase.google.com и зарегистрируйте в нём веб-приложение. В Authentication включите Email/Password.
2. Создайте Cloud Firestore, базу (default) в производственном режиме. В разделе Rules вставьте содержимое firestore.rules и нажмите Publish. Используйте отдельную базу, чтобы не заменить правила другого приложения.
3. Скопируйте config.example.json в config.json рядом с pubspec.yaml. В настройках веб-приложения найдите firebaseConfig. Перенесите projectId в PROJECT_ID, appId в APP_ID, messagingSenderId в SENDER_ID и apiKey в API_KEY. Все значения должны быть строками. Не вставляйте ключ сервисного аккаунта или пароли.
4. Запустите приложение с настройками

       flutter run -d chrome --web-port=8080 --dart-define-from-file=config.json

5. После регистрации можно загрузить работы и опубликовать подборку. Ссылка на localhost доступна только на том же компьютере при запущенном сервере.

## Firebase Hosting

Установите Firebase CLI, авторизуйтесь и подставьте ID проекта вместо YOUR_PROJECT_ID. Файл firebase.json уже есть. Команда deploy публикует сайт на хостинге выбранного проекта.

    firebase login
    flutter build web --release --dart-define-from-file=config.json
    firebase deploy --only hosting --project YOUR_PROJECT_ID

После развёртывания скопируйте ссылку на подборку с домена Hosting. Опубликованные работы и контакты доступны всем, у кого есть ссылка.

## Проверка

    flutter analyze
    flutter test
    flutter build web --release

В GitHub Actions предусмотрена проверка демо-сборки. Она не проверяет Firebase. Архитектура описана в docs/development.md.

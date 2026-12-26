@echo off
chcp 65001 >nul
echo === 1/4 توليد مجلد android ===
call flutter create --platforms=android --org com.example --project-name anker_store_app .
echo === 2/4 نسخ ايقونة التطبيق ===
xcopy /E /Y /I app_icons android\app\src\main\res >nul
echo === 3/4 تحميل المكتبات ===
call flutter pub get
echo === 4/4 تشغيل التطبيق ===
call flutter run

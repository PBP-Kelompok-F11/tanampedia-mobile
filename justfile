version := "1.0.0"

default:
    @just --list

runweb:
    flutter run -d chrome --web-port=8080 --dart-define=API_BASE_URL=http://127.0.0.1:8000
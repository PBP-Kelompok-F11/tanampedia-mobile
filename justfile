version := "1.0.0"

default:
    @just --list

rlweb:
    flutter run -d chrome --web-port=8080 --dart-define=API_BASE_URL=http://127.0.0.1:8000

rrweb:
    flutter run -d chrome --web-port=8080 --dart-define=API_BASE_URL=https://muhammad-fairus51-tanampedia.pws.cs.ui.ac.id

rr:
    flutter run --dart-define=API_BASE_URL=https://muhammad-fairus51-tanampedia.pws.cs.ui.ac.id
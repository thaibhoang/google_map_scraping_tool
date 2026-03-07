Cach su dung tool:

Thêm google map key của bạn vào file .env với tên "GOOGLE_MAPS_API_KEY"

ruby version mình dùng là 3.4.1
rails 8

Chạy lệnh:
$ bunle install

Tìm kiếm các quận lớn của Hà Nội, Sài Gòn, Đà Nẵng
$ rake "scan:full[TEXT BẠN MUỐN TÌM KIẾM]"

Tìm kiếm tự do
$ rake "scan:dentists[TEXT BẠN MUỐN TÌM KIẾM]"

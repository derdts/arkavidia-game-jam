extends Control

signal start_requested

const EULA_TEXT := """1. Dengan membuka game ini, kamu setuju bahwa kami berhak menampilkan iklan kapan saja, di mana saja, sebanyak yang kami mau.

2. Kamu setuju mendengarkan tutorial tentang cara berjalan, termasuk berjalan ke kiri dan ke kanan, sebanyak yang diperlukan.

3. Peluang mendapatkan item terbaik adalah 1 banding 86. Angka ini dapat berubah tanpa pemberitahuan.

4. Kami berhak mengubah isi perjanjian ini saat kamu sedang membacanya.

5. Fitur yang kamu sukai dapat menjadi berbayar kapan saja, termasuk fitur melompat.

6. Kamu setuju bahwa "kemajuan" berarti membeli kemajuan.

7. Data permainanmu akan dipakai untuk memahami mengapa kamu belum membeli apa-apa.

8. Kami berhak mengirim notifikasi pukul 03.00 untuk mengingatkan kamu agar bermain.

9. Tombol "Saya Tidak Setuju" hanyalah hiasan.

10. Dengan menggulir sampai bawah, kamu mengaku telah membaca semuanya, padahal tidak.

11. Jika ada bagian dari perjanjian ini yang tidak masuk akal, itu memang disengaja.

12. Terima kasih telah memilih kami. Sebenarnya kamu tidak punya pilihan lain."""

@onready var page_title: Control = $PageJudul
@onready var page_eula: Control = $PageEula
@onready var page_login: Control = $PageLogin

@onready var start_button: Button = %MulaiButton
@onready var eula_text: Label = %EulaText
@onready var eula_scroll: ScrollContainer = %Scroll
@onready var agree_check: CheckBox = %SetujuCheck
@onready var eula_note: Label = %CatatanLabel
@onready var eula_decline: Button = %TolakButton
@onready var eula_next: Button = %LanjutButton
@onready var user_edit: LineEdit = %UserEdit
@onready var pass_edit: LineEdit = %PassEdit
@onready var status_label: Label = %StatusLabel
@onready var login_button: Button = %MasukButton

var _logging_in := false


func _ready() -> void:
	eula_text.text = EULA_TEXT
	start_button.pressed.connect(func(): _show_page(page_eula))
	eula_scroll.get_v_scroll_bar().value_changed.connect(_on_eula_scrolled)
	agree_check.toggled.connect(_on_agree_toggled)
	eula_decline.pressed.connect(_on_decline_pressed)
	eula_next.pressed.connect(func(): _show_page(page_login))
	login_button.pressed.connect(_on_login_pressed)
	user_edit.text_submitted.connect(func(_t): pass_edit.grab_focus())
	pass_edit.text_submitted.connect(func(_t): _on_login_pressed())
	get_tree().create_timer(20.0).timeout.connect(_enable_agree)
	_show_page(page_title)


func _show_page(page: Control) -> void:
	page_title.visible = page == page_title
	page_eula.visible = page == page_eula
	page_login.visible = page == page_login
	if page == page_title:
		start_button.grab_focus()
	elif page == page_login:
		user_edit.grab_focus()


func _on_eula_scrolled(_value: float) -> void:
	var bar := eula_scroll.get_v_scroll_bar()
	if bar.value + bar.page >= bar.max_value - 2.0:
		_enable_agree()


func _enable_agree() -> void:
	if not agree_check.disabled:
		return
	agree_check.disabled = false
	eula_note.text = "Terima kasih sudah membaca. (Kami tahu kamu hanya menggulir.)"


func _on_agree_toggled(toggled_on: bool) -> void:
	eula_next.disabled = not toggled_on


func _on_decline_pressed() -> void:
	eula_note.text = "Kami tetap menganggapmu setuju. Silakan lanjut."
	agree_check.disabled = false
	agree_check.button_pressed = true


func _on_login_pressed() -> void:
	if _logging_in:
		return
	var user_name := user_edit.text.strip_edges()
	if user_name.is_empty():
		status_label.text = "Isi dulu username-nya."
		return
	_logging_in = true
	login_button.disabled = true
	status_label.text = "Memverifikasi akun..."
	await get_tree().create_timer(1.0).timeout
	if not is_inside_tree():
		return
	status_label.text = "Server sedang sibuk. Mencoba lagi..."
	await get_tree().create_timer(1.0).timeout
	if not is_inside_tree():
		return
	status_label.text = "Selamat datang, %s! Mengunduh pembaruan wajib..." % user_name
	await get_tree().create_timer(1.2).timeout
	if not is_inside_tree():
		return
	start_requested.emit()
	if get_node_or_null("/root/GameFlow") == null:
		get_tree().change_scene_to_file("res://scenes/levels/Level1_Ads.tscn")

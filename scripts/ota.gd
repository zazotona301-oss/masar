extends Node

# Content updates without a new APK.
#
# The APK carries a base content pack (res://data/content.json). On launch we ask
# GitHub for the newest release; if its version is newer than what we already
# have, we download the small content pack, keep it in user://, and load it over
# the base pack. Anything that goes wrong leaves the bundled content in place.

signal content_ready

const API_URL := "https://api.github.com/repos/zazotona301-oss/masar/releases/latest"
const ASSET_NAME := "masar_content.pck"
const LOCAL_PACK := "user://content.pck"
const LOCAL_VERSION := "user://content_version.txt"
const BUNDLED := "res://data/content.json"

var remote_version := 0
var busy := false
var req: HTTPRequest


func _ready() -> void:
	if OS.has_feature("web"):
		return
	_load_saved_pack()
	_check.call_deferred()


func bundled_version() -> int:
	return _read_version(BUNDLED)


func current_version() -> int:
	var v := bundled_version()
	if FileAccess.file_exists(LOCAL_VERSION):
		v = maxi(v, int(FileAccess.get_file_as_string(LOCAL_VERSION).strip_edges().to_int()))
	return v


func _load_saved_pack() -> void:
	if not FileAccess.file_exists(LOCAL_PACK):
		return
	if ProjectSettings.load_resource_pack(LOCAL_PACK, true):
		content_ready.emit()


func _check() -> void:
	if busy:
		return
	busy = true
	req = HTTPRequest.new()
	req.timeout = 7.0
	add_child(req)
	req.request_completed.connect(_on_meta)
	var err := req.request(API_URL, ["Accept: application/vnd.github+json", "User-Agent: masar"], HTTPClient.METHOD_GET, "")
	if err != OK:
		_finish()


func _on_meta(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		_finish()
		return
	var data = JSON.parse_string(body.get_string_from_utf8())
	if not (data is Dictionary):
		_finish()
		return
	var tag := str(data.get("tag_name", ""))
	remote_version = _parse_version(tag)
	if remote_version <= current_version():
		_finish()
		return
	var url := ""
	var assets = data.get("assets", [])
	if assets is Array:
		for a in assets:
			if a is Dictionary and str(a.get("name", "")) == ASSET_NAME:
				url = str(a.get("browser_download_url", ""))
	if url == "":
		_finish()
		return
	_download(url)


func _download(url: String) -> void:
	if req != null and is_instance_valid(req):
		req.queue_free()
	req = HTTPRequest.new()
	req.timeout = 40.0
	add_child(req)
	req.download_file = LOCAL_PACK
	req.request_completed.connect(_on_download)
	var err := req.request(url, ["User-Agent: masar"], HTTPClient.METHOD_GET, "")
	if err != OK:
		_finish()


func _on_download(result: int, code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		_clean_pack()
		_finish()
		return
	if not ProjectSettings.load_resource_pack(LOCAL_PACK, true):
		_clean_pack()
		_finish()
		return
	var f := FileAccess.open(LOCAL_VERSION, FileAccess.WRITE)
	if f != null:
		f.store_string(str(remote_version))
		f.close()
	content_ready.emit()
	_finish()


func _clean_pack() -> void:
	if FileAccess.file_exists(LOCAL_PACK):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(LOCAL_PACK))


func _finish() -> void:
	busy = false
	if req != null and is_instance_valid(req):
		req.queue_free()
		req = null


func _parse_version(tag: String) -> int:
	var digits := ""
	for i in tag.length():
		var c := tag[i]
		if c >= "0" and c <= "9":
			digits += c
		elif digits != "":
			break
	return digits.to_int()


func _read_version(path: String) -> int:
	if not FileAccess.file_exists(path):
		return 0
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if data is Dictionary:
		return int(data.get("version", 0))
	return 0

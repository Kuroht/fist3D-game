# Copies the models we use out of the pack zips (in the assets folder:
# ASSETS environment variable, default F:/Assets) into game/art/models/:
# Quaternius models into quaternius/, KayKit models into kaykit/.
# Big textures are shrunk: the toon shading only needs the colour maps sharp,
# so normal and roughness maps go small.
# Usage: npm run models   (headless; safe to run again, it overwrites)
extends SceneTree

const OUT_DIR := "res://game/art/models/quaternius/"
## KayKit copies start with this, and land in art_source/ instead.
const KAYKIT := "kaykit/"
const KAYKIT_DIR := "res://game/art/models/"
## Colour textures are shrunk to this width at most, other maps to DETAIL_SIZE.
const COLOUR_SIZE := 1024
const DETAIL_SIZE := 256
## The Ultimate Monsters zip keeps the name it downloaded with.
const ULTIMATE := "Ultimate Monsters-20261219T155826Z-1-001"
const DUNGEON := "KayKit_Dungeon_Pack_1.1_FREE"

## [zip name, folder in the zip, folder under OUT_DIR, file names (empty = every file)].
const COPIES: Array[Array] = [
	["Universal Base Characters[Standard]", "Base Characters/Godot - UE", "bodies", []],
	["Universal Base Characters[Standard]", "Hairstyles/Rigged to Head Bone/glTF (Godot -Unreal)", "hair", []],
	["Modular Character Outfits - Fantasy[Standard]", "Exports/glTF (Godot-Unreal)/Outfits", "outfits", []],
	["Universal Animation Library[Standard]", "Unreal-Godot", "animations", ["UAL1_Standard.glb"]],
	["Monster Pack Animated by Quaternius", "FBX", "monsters", []],
	["KayKit Adventurers", "KayKit_Adventurers_2.0_FREE/Characters/gltf", "kaykit/characters", []],
	["KayKit Adventurers", "KayKit_Adventurers_2.0_FREE/Assets/gltf", "kaykit/items", []],
	["KayKit Skeletons", "KayKit_Skeletons_1.1_FREE/characters/gltf", "kaykit/skeletons", []],
	["KayKit Skeletons", "KayKit_Skeletons_1.1_FREE/assets/gltf", "kaykit/skeleton_items", []],
	["KayKit Character Animations", "KayKit_Character_Animations_1.1/Animations/gltf/Rig_Medium", "kaykit/animations", []],
	# Foes. The three Ultimate Monsters folders share some names, so each keeps its own.
	[ULTIMATE, "Ultimate Monsters/Big/glTF", "ultimate/big", []],
	[ULTIMATE, "Ultimate Monsters/Blob/glTF", "ultimate/blob", []],
	[ULTIMATE, "Ultimate Monsters/Flying/glTF", "ultimate/flying", []],
	[DUNGEON, DUNGEON + "/Assets/gltf", "kaykit/dungeon", ["key.gltf", "key.bin", "dungeon_texture.png"]],
]
## Licence files, copied next to the models (packs that have one).
const LICENCES: Dictionary[String, String] = {
	"Universal Base Characters[Standard]": "License_Standard.txt",
	"Modular Character Outfits - Fantasy[Standard]": "License_Standard.txt",
	"Universal Animation Library[Standard]": "License.txt",
	"KayKit Adventurers": "KayKit_Adventurers_2.0_FREE/License.txt",
	"KayKit Skeletons": "KayKit_Skeletons_1.1_FREE/License.txt",
	"KayKit Character Animations": "KayKit_Character_Animations_1.1/License.txt",
	ULTIMATE: "Ultimate Monsters/License.txt",
	DUNGEON: DUNGEON + "/License.txt",
}
## Copies of textures under a second name ("_png.png") that the glTFs don't need.
const SKIPPED_SUFFIX := "_png.png"


func _initialize() -> void:
	var assets := OS.get_environment("ASSETS") if OS.has_environment("ASSETS") else "F:/Assets"
	for copy: Array in COPIES:
		_copy_folder(assets + "/" + str(copy[0]) + ".zip", str(copy[0]), str(copy[1]), str(copy[2]), copy[3])
	for pack: String in LICENCES:
		var entry: String = LICENCES[pack]
		# Names end at "[" or a download date ("...[Standard]", "...-20261219..."); entries with a folder are full paths.
		var licence_name := "licence_" + pack.get_slice("[", 0).get_slice("-20", 0).to_snake_case().replace(" ", "") + ".txt"
		var path := entry if entry.contains("/") else pack + "/" + entry
		var folder := KAYKIT_DIR + KAYKIT if pack.begins_with("KayKit") else OUT_DIR
		_copy_files(assets + "/" + pack + ".zip", path, folder + licence_name)
	quit()


func _copy_folder(zip_path: String, top: String, folder: String, target: String, names: Array) -> void:
	var zip := ZIPReader.new()
	if zip.open(zip_path) != OK:
		push_error("Missing pack: " + zip_path)
		return
	var out := (KAYKIT_DIR if target.begins_with(KAYKIT) else OUT_DIR) + target + "/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	# Some zips keep everything under a top folder named like the zip, some don't.
	for prefix: String in [top + "/" + folder + "/", folder + "/"]:
		for entry: String in zip.get_files():
			var file_name := entry.trim_prefix(prefix)
			if not entry.begins_with(prefix) or file_name.contains("/") or file_name == "":
				continue
			if file_name.ends_with(SKIPPED_SUFFIX) or (not names.is_empty() and not names.has(file_name)):
				continue
			_save(file_name, zip.read_file(entry), out)
	zip.close()


func _save(file_name: String, bytes: PackedByteArray, out: String) -> void:
	# KayKit colours come from small palette textures: copy them untouched.
	if file_name.get_extension() == "png" and not out.contains("/" + KAYKIT):
		var image := Image.new()
		image.load_png_from_buffer(bytes)
		var is_colour := file_name.contains("BaseColor") or file_name.contains("Dark") or file_name.contains("Eye_Brown")
		var largest := COLOUR_SIZE if is_colour else DETAIL_SIZE
		if image.get_width() > largest:
			image.resize(largest, largest * image.get_height() / image.get_width(), Image.INTERPOLATE_LANCZOS)
		image.save_png(out + file_name)
		print("  ", out + file_name, " ", image.get_size())
		return
	if file_name.get_extension() == "gltf":
		# Some glTFs ask for "X_png.png" where the pack ships "X.png".
		bytes = bytes.get_string_from_utf8().replace(SKIPPED_SUFFIX, ".png").to_utf8_buffer()
	var file := FileAccess.open(out + file_name, FileAccess.WRITE)
	file.store_buffer(bytes)
	file.close()
	print("  ", out + file_name)


func _copy_files(zip_path: String, entry: String, target: String) -> void:
	var zip := ZIPReader.new()
	if zip.open(zip_path) != OK:
		return
	var file := FileAccess.open(target, FileAccess.WRITE)
	file.store_buffer(zip.read_file(entry))
	file.close()
	zip.close()

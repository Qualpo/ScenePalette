@tool
extends TabContainer
class_name ScenePalettePanel
signal set_scene(scene:Node2D)
@export var palettes : Array[ScenePalette]

enum ItemEditModes {ADDING,EDITING,ADDING_PALETTE,EDITING_PALETTE}

var cur_item_edit_mode : ItemEditModes

var editing_palette : ScenePalette
var editing_item : ScenePaletteItem
var editing_id : int

var selected_packed_scene : PackedScene
var selected_icon : Texture2D

static var palette_directory : String

@onready var pp = preload("res://addons/scene_palette/panel/palette_panel_panel.tscn")
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var file = FileAccess.open("res://addons/scene_palette/palette_directory.txt",FileAccess.READ)
	if file:
		palette_directory = file.get_as_text()
	if palette_directory.is_empty():
		$Setup.show()
		set("tab_0/disabled",true)
	else:
		GetPalettesFromDir(palette_directory)
	var fs = EditorInterface.get_resource_filesystem()
	fs.filesystem_changed.connect(fs_change)
func fs_change():
	if not palette_directory.is_empty():
		ComparePalettesFromDir(palette_directory)
func ComparePalettesFromDir(dir):
	var p :Array[ScenePalette]
	var pd = DirAccess.open(dir)
	for f in pd.get_files():
		var t = ResourceLoader.get_resource_type(dir+"/"+f)
		if t == "Resource":
			var palette = load(dir+"/"+f)
			if palette is ScenePalette:
				p.append(palette)
	var final:Array[ScenePalette]
	for pal in palettes:
		if p.has(pal):
			final.append(pal)
	palettes = final
	for pal in p:
		if not final.has(pal):
			palettes.append(pal)
	add_palettes()
func GetPalettesFromDir(dir):
	palettes.clear()
	var pd = DirAccess.open(dir)
	for f in pd.get_files():
		var t = ResourceLoader.get_resource_type(dir+"/"+f)
		if t == "Resource":
			var palette = load(dir+"/"+f)
			if palette is ScenePalette:
				palettes.append(palette)
	add_palettes()
func add_palettes():
	for c in $Palettes/VBoxContainer.get_children():
		if c == $Palettes/VBoxContainer/AddPalette:
			continue
		c.queue_free()
	for p in palettes:
		var pp_panel = pp.instantiate()
		pp_panel.palette = p
		$Palettes/VBoxContainer.add_child(pp_panel)
		pp_panel.item_selected.connect(Selected)
		pp_panel.add_item.connect(AddItem)
		pp_panel.edit_item.connect(EditItem)
		pp_panel.edit_palette.connect(EditPalette)
		pp_panel.move_palette_up.connect(MovePaletteUp)
		pp_panel.move_palette_down.connect(MovePaletteDown)
	$Palettes/VBoxContainer/AddPalette.move_to_front()
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
func Selected(item:ScenePaletteItem):
	if item.scene:
		set_scene.emit(item.scene.instantiate())

func AddItem(palette:ScenePalette):
	$AddItem/Panel/VBoxContainer/Identifier.hide()
	editing_palette = palette
	editing_item = ScenePaletteItem.new()
	cur_item_edit_mode = ItemEditModes.ADDING
	$AddItem/Panel/VBoxContainer/Name/LineEdit.text = ""
	$AddItem/Panel/VBoxContainer/Scene/AddItemScene.edited_resource = null
	$AddItem/Panel/VBoxContainer/Icon/AddItemIcon.edited_resource = null
	$AddItem/Panel/VBoxContainer/Icon.show()
	$AddItem/Panel/VBoxContainer/Scene.show()
	selected_packed_scene = null
	selected_icon = null
	$AddItem.title = "Add Item"
	$AddItem/Panel/VBoxContainer/Add.text = "Add Item"
	$AddItem/Panel/VBoxContainer/Delete.hide()
	$AddItem.visible = true
func EditItem(palette:ScenePalette,item:ScenePaletteItem):
	$AddItem/Panel/VBoxContainer/Identifier.hide()
	$AddItem.title = "Edit Item"
	editing_item = item
	editing_palette = palette
	cur_item_edit_mode = ItemEditModes.EDITING
	$AddItem/Panel/VBoxContainer/Icon.show()
	$AddItem/Panel/VBoxContainer/Scene.show()
	$AddItem/Panel/VBoxContainer/Name/LineEdit.text = item.name
	$AddItem/Panel/VBoxContainer/Scene/AddItemScene.edited_resource = item.scene
	selected_packed_scene = item.scene
	selected_icon = item.icon
	$AddItem/Panel/VBoxContainer/Icon/AddItemIcon.edited_resource = item.icon
	$AddItem/Panel/VBoxContainer/Add.text = "Apply"
	$AddItem/Panel/VBoxContainer/Delete.show()
	$AddItem.visible = true
	
func _on_add_item_pressed() -> void:
	if not cur_item_edit_mode == ItemEditModes.EDITING_PALETTE and not cur_item_edit_mode == ItemEditModes.ADDING_PALETTE:
		if not selected_packed_scene:
			return
		editing_item.name = $AddItem/Panel/VBoxContainer/Name/LineEdit.text
		editing_item.scene = selected_packed_scene
		editing_item.icon = selected_icon
		if cur_item_edit_mode == ItemEditModes.ADDING: editing_palette.items.append(editing_item)
		editing_palette.item_list_edited.emit()
		ResourceSaver.save(editing_palette,editing_palette.resource_path)
	elif cur_item_edit_mode == ItemEditModes.ADDING_PALETTE:
		if $AddItem/Panel/VBoxContainer/Identifier/LineEdit.text in [" ","","	"]:
			return
		var p = ScenePalette.new()
		p.name = $AddItem/Panel/VBoxContainer/Name/LineEdit.text
		
		var path = palette_directory+"/"+$AddItem/Panel/VBoxContainer/Identifier/LineEdit.text+".tres"
		ResourceSaver.save(p,path)
		palettes.append(load(path))
		add_palettes()
	else:
		editing_palette.name = $AddItem/Panel/VBoxContainer/Name/LineEdit.text
		editing_palette.name_changed.emit()
	$AddItem.visible = false
	editing_palette = null
	editing_item = null
	selected_icon = null
	selected_packed_scene = null
	$AddItem/Panel/VBoxContainer/Name/LineEdit.text = ""
	$AddItem/Panel/VBoxContainer/Scene/AddItemScene.edited_resource = null
	$AddItem/Panel/VBoxContainer/Icon/AddItemIcon.edited_resource = null
	


func _on_add_item_scene_resource_changed(resource: Resource) -> void:
	selected_packed_scene = resource


func _on_add_item_icon_resource_changed(resource: Resource) -> void:
	selected_icon = resource


func _on_add_item_close_requested() -> void:
	$AddItem.visible = false


func _on_add_palette_pressed() -> void:
	$AddItem/Panel/VBoxContainer/Identifier/LineEdit.text = ""
	$AddItem/Panel/VBoxContainer/Name/LineEdit.text = ""
	$AddItem/Panel/VBoxContainer/Identifier.show()
	$AddItem/Panel/VBoxContainer/Icon.hide()
	$AddItem/Panel/VBoxContainer/Scene.hide()
	$AddItem.title = "Adding Palette"
	$AddItem/Panel/VBoxContainer/Add.text = "Add Palette"
	cur_item_edit_mode = ItemEditModes.ADDING_PALETTE
	$AddItem/Panel/VBoxContainer/Delete.hide()
	$AddItem.visible = true
	
	#palettes.append(ScenePalette.new())
	#add_palettes()


func _on_cancel_pressed() -> void:
	$AddItem.visible = false
	editing_palette = null
	editing_item = null
	selected_icon = null
	selected_packed_scene = null
	$AddItem/Panel/VBoxContainer/Name/LineEdit.text = ""
	$AddItem/Panel/VBoxContainer/Scene/AddItemScene.edited_resource = null
	$AddItem/Panel/VBoxContainer/Icon/AddItemIcon.edited_resource = null

func SwapArray(input:Array,from:int,to:int)->Array:
	var output : Array[ScenePalette]
	for i in range(input.size()):
		if i == from:
			output.append(input[to])
		elif i == to:
			output.append(input[from])
		else:
			output.append(input[i])
	return output
func EditPalette(index:int):
	$AddItem/Panel/VBoxContainer/Identifier.hide()
	editing_id = index
	editing_palette = palettes[index]
	$AddItem/Panel/VBoxContainer/Icon.hide()
	$AddItem/Panel/VBoxContainer/Scene.hide()
	$AddItem/Panel/VBoxContainer/Name/LineEdit.text = editing_palette.name
	$AddItem.title = "Editing Palette"
	$AddItem/Panel/VBoxContainer/Add.text = "Apply"
	cur_item_edit_mode = ItemEditModes.EDITING_PALETTE
	$AddItem/Panel/VBoxContainer/Delete.show()
	$AddItem.visible = true
	
func MovePaletteUp(index:int):
	if index <= 0:
		return
	palettes = SwapArray(palettes,index,index-1)
	$Palettes/VBoxContainer.move_child($Palettes/VBoxContainer.get_child(index),index-1)
func MovePaletteDown(index:int):
	if index >= palettes.size():
		return
	palettes = SwapArray(palettes,index,index+1)
	$Palettes/VBoxContainer.move_child($Palettes/VBoxContainer.get_child(index),index+1)
func _on_delete_pressed() -> void:
	$AddItem.visible = false
	if cur_item_edit_mode == ItemEditModes.EDITING:
		
		editing_palette.items.remove_at(editing_palette.items.find(editing_item))
		editing_palette.item_list_edited.emit()
	else:
		var path = palettes[editing_id].resource_path
		var dir = DirAccess.open(palette_directory)
		if dir:
			dir.remove(path.get_file())
			var fs = EditorInterface.get_resource_filesystem()
			if not fs.is_scanning():
				fs.scan()
		palettes.remove_at(editing_id)
		$Palettes/VBoxContainer.get_child(editing_id).queue_free()
		
	editing_palette = null
	editing_item = null
	selected_icon = null
	selected_packed_scene = null
	$AddItem/Panel/VBoxContainer/Name/LineEdit.text = ""
	$AddItem/Panel/VBoxContainer/Scene/AddItemScene.edited_resource = null
	$AddItem/Panel/VBoxContainer/Icon/AddItemIcon.edited_resource = null


func _on_folder_button_pressed() -> void:
	$Setup/EditorFileDialog.popup()


func _on_editor_file_dialog_dir_selected(dir: String) -> void:
	palette_directory = dir
	GetPalettesFromDir(dir)
	set("tab_0/disabled",false)
	var file = FileAccess.open("res://addons/scene_palette/palette_directory.txt",FileAccess.WRITE)
	if file:
		file.store_string(dir)
	$Palettes.show()

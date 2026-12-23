@tool
extends FoldableContainer

@export var palette : ScenePalette
@onready var item_list = $VBoxContainer/ScrollContainer/Items
@onready var add_texture = preload("res://addons/scene_palette/button/add_button.png")
signal preview_item_added
signal item_selected(item:ScenePaletteItem)
signal add_item(palette:ScenePalette)
signal edit_item(palette:ScenePalette,item:ScenePaletteItem)
signal edit_palette(index:int)
signal move_palette_up(index:int)
signal move_palette_down(index:int)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$VBoxContainer/ScrollContainer/Items.panel = self
	if palette:
		
		title = palette.name
		create_list()
		palette.item_list_edited.connect(create_list)
		palette.name_changed.connect(ChangeName)
func create_list():
	if not palette:
		return
	item_list.clear()
	for i in palette.items:
		if i.icon:
			item_list.add_item(i.name,i.icon)
		else:
			if i.scene:
				var previewer = EditorInterface.get_resource_previewer()
				previewer.queue_resource_preview(i.scene.resource_path,self,"add_preview_item",i)
			else:
				item_list.add_item("Error")
	item_list.add_item("",add_texture)
func add_preview_item(path: String, preview: Texture2D, thumbnail_preview: Texture2D, userdata: Variant) -> void:
	if thumbnail_preview:
		item_list.add_item(userdata.name,thumbnail_preview)
	elif preview:
		item_list.add_item(userdata.name,preview)
	preview_item_added.emit()
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_v_box_container_item_clicked(index: int, at_position: Vector2, mouse_button_index: int) -> void:
	if mouse_button_index == 1:
		if index == item_list.item_count-1:
			add_item.emit(palette)
		elif index < palette.items.size():
			if palette.items[index].scene:
				item_selected.emit(palette.items[index])
		var ev = InputEventKey.new()
		ev.physical_keycode = KEY_B
		ev.pressed = true
		Input.parse_input_event(ev)
	elif mouse_button_index == 2:
		if index < palette.items.size():
			edit_item.emit(palette,palette.items[index])


func ChangeName():
	title = palette.name


func _on_edit_button_pressed() -> void:
	edit_palette.emit(get_index())


func _on_up_pressed() -> void:
	move_palette_up.emit(get_index())


func _on_down_pressed() -> void:
	move_palette_down.emit(get_index())

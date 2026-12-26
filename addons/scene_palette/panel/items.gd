@tool
extends ItemList

var panel : Control

var mouse_down : bool = false
var start_position : int


func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	if data is Dictionary:
		if data.has("files"):
			for f:String in data["files"]:
				if f.get_extension() == "tscn":
					return true
				elif f.get_extension() in ResourceLoader.get_recognized_extensions_for_type("Texture2D"):
					return true

	return false
func GetLinearPos(pos:Vector2)->int:
	print(pos)
	var index : int
	#size 66x87
	#margin 1x1
	pos.x = int(pos.x-1)/67
	pos.y = int(pos.y-1)/88
	var columns : int = ((size.x-14)/67)
	print(columns)
	index = pos.x + pos.y * columns
	return index
func GetLinearPosOffset(pos:Vector2)->int:
	print(pos)
	var index : int
	#size 66x87
	#margin 1x1
	pos.x = int(pos.x+33)/67
	pos.y = int(pos.y-1)/88
	var columns : int = ((size.x-14)/67)

	index = pos.x + pos.y * columns
	return index
	
func _drop_data(at_position: Vector2, data: Variant) -> void:
	var merge_array :Array[ScenePaletteItem]
	if data is Dictionary:
		if data.has("files"):
			for f:String in data["files"]:
				if f.get_extension() == "tscn":
					var item = ScenePaletteItem.new()
					var n = f.get_file()
					item.name = n.replace("."+n.get_extension(),"")
					item.scene = load(f)
					merge_array.append(item)
				else:
					var i = panel.palette.items
					var l = GetLinearPos(at_position)
					if l< i.size():
						i[l].icon = load(f)
					
	var final_array :Array[ScenePaletteItem]
	var lin = clamp(GetLinearPosOffset(at_position),0,panel.palette.items.size()-1)
	if panel.palette.items.size()==0:
		final_array.append_array(merge_array)
	for i in range(panel.palette.items.size()):
		if i == lin:
			final_array.append_array(merge_array)
			final_array.append(panel.palette.items[i])
		else:
			final_array.append(panel.palette.items[i])


	panel.palette.items = final_array
	
	panel.create_list()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == 1:
			mouse_down = event.pressed
			if event.pressed:
				start_position = GetLinearPos(get_local_mouse_position())
			else:
				if start_position >= panel.palette.items.size():
					return
				var mp = GetLinearPos(get_local_mouse_position())
				if mp >= panel.palette.items.size():
					return
				if start_position != mp:
					
					var final_array : Array[ScenePaletteItem]
					for i in range(panel.palette.items.size()):
						if i == mp:
							final_array.append(panel.palette.items[start_position])
						elif i == start_position:
							final_array.append(panel.palette.items[mp])
						else:
							final_array.append(panel.palette.items[i])
					panel.palette.items = final_array
					panel.create_list()

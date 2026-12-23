@icon("res://addons/scene_palette/button/palette.svg")
@tool
extends Resource
class_name ScenePalette


@export var name : String
@export var items : Array[ScenePaletteItem]

signal name_changed
signal item_list_edited

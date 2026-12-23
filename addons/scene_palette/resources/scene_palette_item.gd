@tool
extends Resource
class_name ScenePaletteItem


@export var name : String
@export_multiline() var description: String
@export var scene : PackedScene
@export var icon:Texture2D

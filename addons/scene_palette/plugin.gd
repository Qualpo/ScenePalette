@tool
extends EditorPlugin

var scene_painter : ScenePaint2DEditor
var panel_scene = preload("res://addons/scene_palette/panel/palette_panel.tscn")
var _scene_paint_btn: Button
var palette_panel :ScenePalettePanel
var palette_dock : EditorDock
func _enable_plugin() -> void:
	# Add autoloads here.
	pass


func _disable_plugin() -> void:
	# Remove autoloads here.
	pass


func _enter_tree() -> void:
	# Initialization of the plugin goes here.
	scene_painter = EditorInterface.get_scene_paint_2d()
	palette_panel = panel_scene.instantiate()
	palette_panel.set_scene.connect(activate_painter)
	palette_panel.set_scene.connect(scene_painter.set_painted_scene)
	var dock = EditorDock.new()
	dock.available_layouts = 7
	dock.title = "Scene Palette"
	dock.dock_icon = preload("res://addons/scene_palette/button/palette.svg")
	dock.default_slot = EditorDock.DOCK_SLOT_BOTTOM
	dock.add_child(palette_panel)
	add_dock(dock)
	palette_dock = dock
	

	var base := EditorInterface.get_base_control()
	var paint_icon := EditorInterface.get_editor_theme().get_icon("Paint", "EditorIcons")
	
	var ed_2d := base.find_children("*", "CanvasItemEditor", true, false)
	if not ed_2d.is_empty():
		for btn: Button in ed_2d[0].find_children("*", "Button", true, false):
			if btn.icon == paint_icon and btn.toggle_mode:
				_scene_paint_btn = btn
				break
	
func activate_painter(node:Node2D):
	if not _scene_paint_btn.button_pressed:
		_scene_paint_btn.button_pressed = true
		_scene_paint_btn.pressed.emit()
func _exit_tree() -> void:
	# Clean-up of the plugin goes here.
	scene_painter = null
	remove_dock(palette_dock)
	palette_dock.queue_free()
	palette_dock = null

extends TextureButton


func _on_button_down() -> void:
	material.set("shader_parameter/hover_amount", 1.0)


func _on_button_up() -> void:
	material.set("shader_parameter/hover_amount", 0.0)


func _on_mouse_entered() -> void:
	material.set("shader_parameter/press_amount", 1.0)


func _on_mouse_exited() -> void:
	material.set("shader_parameter/press_amount", 0.0)

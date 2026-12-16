@tool
@icon("res://addons/animated_label/LabelSettings.svg")
extends Resource
class_name AnimatedLabelSettings

## SpriteFrames the label will use to display characters.[br]
## Characters will attempt to use itself as the animation name, unless defined in [member character_aliases].
@export var font: SpriteFrames:
	set(value):
		var _font: SpriteFrames = font
		
		font = value
		notify_property_list_changed()
		emit_changed()
		sprite_frames_changed.emit(_font)

## Method of displaying each character animation and controlling what happens when animations finish.
@export var animation_playback_style: AnimatedLabel.AnimationPlaybackStyle = AnimatedLabel.AnimationPlaybackStyle.SYNCHRONIZED:
	set(value):
		animation_playback_style = value
		emit_changed()

## Absolute font size. If set to below 0, characters will keep their texture size.
@export_custom(PROPERTY_HINT_NONE, "suffix:px") var font_size: float = -1:
	set(value):
		font_size = value
		emit_changed()

## Absolute line spacing. If set to 0, the width of the biggest character will be used.
@export_custom(PROPERTY_HINT_NONE, "suffix:px") var line_spacing: float:
	set(value):
		line_spacing = value
		emit_changed()

## Characters set as keys in this dictionary will play the animation on its value.[br]
## Characters missing in this dictionary will attempt to use itself as the animation name.
@export var character_aliases: Dictionary[String, StringName]:
	set(value):
		character_aliases = value
		emit_changed()

## Characters set as keys in this dictionary will display with a visual offset.[br]
## Characters missing in this dictionary will be centered.
@export var character_offsets: Dictionary[String, Vector2]:
	set(value):
		character_offsets = value
		emit_changed()

signal sprite_frames_changed(prev_sprite_frames: SpriteFrames)

func _validate_property(property: Dictionary) -> void:
	if property.name == &"character_aliases" and font:
		property.hint = PROPERTY_HINT_TYPE_STRING
		property.hint_string = "%d:;%d/%d:%s" % [
			TYPE_STRING,
			TYPE_STRING,
			PROPERTY_HINT_ENUM,
			",".join(font.get_animation_names()),
		]

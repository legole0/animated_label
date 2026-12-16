@tool
extends Control
class_name AnimatedLabel

@export_multiline() var text: String:
	set(value):
		text = value
		queue_redraw()
		update_letter_list()

@export var label_settings: AnimatedLabelSettings:
	set(value):
		if label_settings != null:
			if label_settings.changed.is_connected(_settings_changed):
				label_settings.changed.disconnect(_settings_changed)
			if label_settings.sprite_frames_changed.is_connected(_sprite_frames_changed):
				label_settings.sprite_frames_changed.disconnect(_sprite_frames_changed)
		
		label_settings = value
		update_configuration_warnings()
		
		if label_settings:
			label_settings.changed.connect(_settings_changed)
			label_settings.sprite_frames_changed.connect(_sprite_frames_changed)

@export var visible_characters: int = -1
@export_range(0, 1, 0.01) var visible_ratio: float = 1

var _font: SpriteFrames
var _letters: PackedStringArray

var _letter_frames_list: Dictionary[StringName, Array] = {}
var _longest_anim_duration: int

var _min_size: Vector2 = Vector2.ZERO:
	set(value):
		_min_size = value
		update_minimum_size()

var _sync_frame: int = 0

enum AnimationPlaybackStyle {
	## No animation playing.
	NONE,
	
	## All the letters will play at the same time.[br][br]
	## If an animation finishes before the longest one,
	## it will pause until the other animations are finished.[br][br]
	## This is the best performant method.
	SYNCHRONIZED,
	
	## If a letter's animation finishes before the longest one
	## it will instantly loop back and desynchronize from the others.[br][br]
	## This method will be the less performant since it has to track
	## the current frame for every letter.
	INSTANT_LOOP
}

func _ready() -> void:
	_sprite_frames_changed()

func update_letter_list() -> void:
	_letters = text.split()

func _settings_changed() -> void:
	queue_redraw()

func _sprite_frames_changed(prev_sprite_frames: SpriteFrames = null) -> void:
	if prev_sprite_frames == label_settings.font:
		return
	update_configuration_warnings()
	_font = label_settings.font
	
	if !_font:
		return
	
	# Recalculate rects and cache them
	_letter_frames_list.clear()
	_longest_anim_duration = 0
	for anim: StringName in _font.get_animation_names():
		for frame: int in _font.get_frame_count(anim):
			if frame > _longest_anim_duration:
				_longest_anim_duration = frame
			
			var frames: Array[Texture2D] = []
			frames.append(_font.get_frame_texture(anim, frame))
			_letter_frames_list[anim] = frames

func _draw() -> void:
	if label_settings == null or label_settings.font == null:
		return
	
	for letter_idx: int in _letters.size():
		var letter: StringName = _letters[letter_idx]
		var frame: int = _sync_frame
		
		if !_letter_frames_list.has(letter):
			return
		
		var letter_frames: Array[Texture2D] = _letter_frames_list[letter]
		if letter_frames.size() - 1 < frame:
			continue
		
		var frame_tex: Texture2D = letter_frames[frame]
		var rect: Rect2 = Rect2(
			Vector2(30 * letter_idx, 0),
			frame_tex.get_size()
			)
		
		
		if frame_tex is AtlasTexture:
			var frame_atlas: Texture2D = frame_tex.atlas
			var source_rect: Rect2 = frame_tex.region
			draw_texture_rect_region(frame_atlas, rect, source_rect)
		elif frame_tex is Texture2D:
			draw_texture_rect(frame_tex, rect, false)

func _get_minimum_size() -> Vector2:
	return _min_size

func _get_configuration_warnings() -> PackedStringArray:
	var warnings: PackedStringArray = []
	
	if !label_settings:
		warnings.append(tr("No label settings found. Label settings are needed to display an animated font, please set it in the inspector."))
	if !label_settings.font:
		warnings.append(tr("No SpriteFrames font found. A font is needed to display text, please set it in the inspector."))
	
	return warnings

extends SceneTree
## Runtime smoke test for the production player rig. This test never changes asset approvals.
const PLAYER_SCENE_PATH := "res://scenes/player.tscn"
const REQUIRED_CLIPS := ["idle", "walk", "run", "jump", "fall", "land"]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := ResourceLoader.load(PLAYER_SCENE_PATH) as PackedScene
	if packed == null:
		push_error("RIG_RUNTIME_FAIL | player scene could not be loaded")
		quit(1)
		return

	var player_root := packed.instantiate()
	root.add_child(player_root)
	await process_frame

	var visual := player_root.get_node_or_null("BodyVisual")
	if visual == null:
		push_error("RIG_RUNTIME_FAIL | BodyVisual is missing")
		player_root.queue_free()
		quit(1)
		return

	var imported_rig := visual.get_node_or_null("ImportedRiggedCharacter")
	if imported_rig == null:
		push_error("RIG_RUNTIME_FAIL | imported player rig was rejected; procedural fallback is active")
		player_root.queue_free()
		quit(1)
		return

	var animation_player := _find_animation_player(imported_rig)
	var skeleton := _find_skeleton(imported_rig)
	if animation_player == null or skeleton == null or skeleton.get_bone_count() < 20:
		push_error("RIG_RUNTIME_FAIL | imported rig lost its AnimationPlayer or humanoid Skeleton3D")
		player_root.queue_free()
		quit(1)
		return

	var landing_clip: Animation = animation_player.get_animation("land")
	if landing_clip == null or landing_clip.loop_mode != Animation.LOOP_NONE:
		push_error("RIG_RUNTIME_FAIL | landing recovery clip must be non-looping")
		player_root.queue_free()
		quit(1)
		return

	for clip_name in REQUIRED_CLIPS:
		if not animation_player.has_animation(clip_name):
			push_error("RIG_RUNTIME_FAIL | required clip missing: " + clip_name)
			player_root.queue_free()
			quit(1)
			return
		var animation: Animation = animation_player.get_animation(clip_name)
		if animation == null or animation.get_track_count() == 0 or animation.length <= 0.0:
			push_error("RIG_RUNTIME_FAIL | empty or zero-length clip: " + clip_name)
			player_root.queue_free()
			quit(1)
			return
		# Verify selection and a small deterministic advance. Waiting for two rendered
		# frames can falsely fail when a short non-looping clip naturally completes.
		animation_player.play(clip_name, 0.0)
		if animation_player.current_animation != clip_name:
			push_error("RIG_RUNTIME_FAIL | AnimationPlayer did not select clip: " + clip_name)
			player_root.queue_free()
			quit(1)
			return
		animation_player.advance(minf(0.05, animation.length * 0.25))
		if animation_player.current_animation != clip_name:
			push_error("RIG_RUNTIME_FAIL | AnimationPlayer lost selected clip while advancing: " + clip_name)
			player_root.queue_free()
			quit(1)
			return
		print("RIG_RUNTIME_CLIP_OK | ", clip_name, " | tracks=", animation.get_track_count(), " | bones=", skeleton.get_bone_count())

	# Exercise the real visual controller: an immediate idle request must not cut off landing recovery.
	visual._play_rigged_animation("landing")
	if animation_player.current_animation != "land":
		push_error("RIG_RUNTIME_FAIL | visual controller did not start landing recovery")
		player_root.queue_free()
		quit(1)
		return
	visual._play_rigged_animation("idle")
	if animation_player.current_animation != "land":
		push_error("RIG_RUNTIME_FAIL | idle request interrupted landing recovery")
		player_root.queue_free()
		quit(1)
		return
	print("RIG_RUNTIME_LANDING_LOCK_OK | idle request did not interrupt non-looping land clip")

	print("RIG_RUNTIME_SMOKE_TEST_PASSED | imported player rig accepted; six core clips played")
	player_root.queue_free()
	quit(0)

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null

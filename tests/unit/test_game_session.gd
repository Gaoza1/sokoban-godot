extends RefCounted

const LEVEL_PATH := "res://data/levels/builtin_001.json"


func _new_session(t: RefCounted) -> GameSession:
	var parsed := LevelDefinition.load_from_file(LEVEL_PATH)
	t.check(parsed.ok, "teaching level loads")
	if not parsed.ok:
		return null
	return GameSession.new(parsed.level)


func run(t: RefCounted) -> void:
	t.begin_suite("GameSession")

	t.test("empty undo is a safe no-op", func() -> void:
		var session := _new_session(t)
		if session == null:
			return
		var before := session.state.state_signature()
		t.check(not session.undo(), "undo returns false")
		t.equal(session.history_size(), 0, "history remains empty")
		t.equal(session.state.state_signature(), before, "state untouched")
		t.equal(session.state.steps, 0, "steps zero")
		t.equal(session.state.pushes, 0, "pushes zero")
	)

	t.test("undo restores a push including player, box and both counters", func() -> void:
		var session := _new_session(t)
		if session == null:
			return
		var initial := session.state.state_signature()
		var pushed := session.try_move(Vector2i.DOWN)
		t.equal(pushed.kind, MoveOutcome.Kind.PUSH, "first move pushes a box")
		t.check(session.state.player != Vector2i(5, 1), "player changed before undo")
		t.equal(session.state.steps, 1, "steps incremented")
		t.equal(session.state.pushes, 1, "pushes incremented")
		t.check(session.undo(), "undo succeeds")
		t.equal(session.state.state_signature(), initial, "full state restored")
		t.equal(session.history_size(), 0, "history popped")
	)

	t.test("64 consecutive undos restore every intermediate state", func() -> void:
		var session := _new_session(t)
		if session == null:
			return
		var signatures: Array[String] = [session.state.state_signature()]
		for index in range(64):
			var direction := Vector2i.RIGHT if index % 2 == 0 else Vector2i.LEFT
			var outcome := session.try_move(direction)
			t.check(outcome.kind == MoveOutcome.Kind.WALK, "history move %d is valid walk" % index)
			signatures.append(session.state.state_signature())
		t.equal(session.history_size(), 64, "64 records stored")
		t.equal(session.state.steps, 64, "64 steps recorded")
		t.equal(session.state.pushes, 0, "alternating walk never pushes")
		for remaining in range(64, 0, -1):
			t.check(session.undo(), "undo at depth %d succeeds" % remaining)
			t.equal(session.state.steps, remaining - 1, "steps restored at %d" % remaining)
			t.equal(session.state.state_signature(), signatures[remaining - 1], "state restored at %d" % remaining)
		t.check(not session.undo(), "no further undo at initial state")
		t.equal(session.history_size(), 0, "history empty")
	)

	t.test("a new move after undo discards the abandoned branch", func() -> void:
		var session := _new_session(t)
		if session == null:
			return
		session.try_move(Vector2i.RIGHT)
		t.check(session.undo(), "undo first branch")
		session.try_move(Vector2i.DOWN)
		t.equal(session.history_size(), 1, "only new branch stored")
		t.equal(session.state.steps, 1, "only new branch counted")
		t.equal(session.state.pushes, 1, "new branch pushed")
	)

	t.test("restart resets board, counters and history even after winning", func() -> void:
		var session := _new_session(t)
		if session == null:
			return
		var initial := session.state.state_signature()
		for direction in [Vector2i.DOWN, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.DOWN]:
			session.try_move(direction)
		t.check(session.completed(), "scripted solve wins")
		t.equal(session.state.steps, 7, "scripted solve steps")
		t.equal(session.state.pushes, 3, "scripted solve pushes")
		t.equal(session.state.boxes_on_goals(), 2, "both boxes on goals")
		t.equal(session.history_size(), 7, "seven records before restart")
		var locked := session.try_move(Vector2i.LEFT)
		t.equal(locked.kind, MoveOutcome.Kind.BLOCKED, "won state blocks moves")
		t.equal(locked.reason, &"already_won", "won reason")
		session.restart()
		t.equal(session.state.state_signature(), initial, "initial state restored")
		t.equal(session.state.steps, 0, "steps reset")
		t.equal(session.state.pushes, 0, "pushes reset")
		t.equal(session.history_size(), 0, "history cleared")
		t.check(not session.completed(), "active again")
	)

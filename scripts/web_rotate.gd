extends Node
## Fullscreen helper for the web build.
## The canvas rotation is gone: it fought Godot's own letterbox maths and
## glitched the render. Now this only asks for fullscreen and, where the
## browser allows it, a landscape orientation lock.

static func auto_landscape() -> void:
	if not OS.has_feature("web"):
		return
	JavaScriptBridge.eval("""
		(function () {
			try {
				var el = document.documentElement;
				if (!document.fullscreenElement && el.requestFullscreen) { el.requestFullscreen(); }
			} catch (e) {}
			try {
				if (screen.orientation && screen.orientation.lock) { screen.orientation.lock('landscape'); }
			} catch (e) {}
		})();
	""", true)


static func toggle() -> void:
	if not OS.has_feature("web"):
		return
	JavaScriptBridge.eval("""
		(function () {
			try {
				if (document.fullscreenElement) {
					if (document.exitFullscreen) { document.exitFullscreen(); }
					return;
				}
				var el = document.documentElement;
				if (el.requestFullscreen) { el.requestFullscreen(); }
			} catch (e) {}
			try {
				if (screen.orientation && screen.orientation.lock) { screen.orientation.lock('landscape'); }
			} catch (e) {}
		})();
	""", true)

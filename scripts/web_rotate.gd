extends Node
## Rotate-to-landscape button for the web build.
## Godot cannot turn a phone on its own, so this asks the browser for a
## landscape orientation lock and, when the browser refuses (it needs
## fullscreen on Safari and Firefox), turns the canvas 90 degrees with CSS.

## Called from the PLAY button (a real user gesture, which browsers require):
## go fullscreen and ask for landscape, then fall back to the CSS turn.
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
			setTimeout(function () {
				if (window.innerWidth >= window.innerHeight) { return; }
				var c = document.getElementById('canvas') || document.querySelector('canvas');
				if (!c || c.dataset.rot === '1') { return; }
				var w = window.innerWidth, h = window.innerHeight;
				c.style.position = 'fixed';
				c.style.width = h + 'px';
				c.style.height = w + 'px';
				c.style.left = ((w - h) / 2) + 'px';
				c.style.top = ((h - w) / 2) + 'px';
				c.style.transform = 'rotate(90deg)';
				c.style.transformOrigin = 'center center';
				c.dataset.rot = '1';
			}, 500);
		})();
	""", true)


static func toggle() -> void:
	if not OS.has_feature("web"):
		return
	JavaScriptBridge.eval("""
		(function () {
			var c = document.getElementById('canvas') || document.querySelector('canvas');
			if (!c) { return; }
			if (c.dataset.rot === '1') {
				c.style.transform = '';
				c.style.position = '';
				c.style.width = '';
				c.style.height = '';
				c.style.left = '';
				c.style.top = '';
				c.dataset.rot = '0';
				return;
			}
			try {
				if (screen.orientation && screen.orientation.lock) {
					screen.orientation.lock('landscape');
				}
			} catch (e) {}
			var w = window.innerWidth, h = window.innerHeight;
			if (w > h) { return; }
			c.style.position = 'fixed';
			c.style.width = h + 'px';
			c.style.height = w + 'px';
			c.style.left = ((w - h) / 2) + 'px';
			c.style.top = ((h - w) / 2) + 'px';
			c.style.transform = 'rotate(90deg)';
			c.style.transformOrigin = 'center center';
			c.dataset.rot = '1';
		})();
	""", true)

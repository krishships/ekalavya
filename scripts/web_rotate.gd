extends Node
## Rotate-to-landscape button for the web build.
## Godot cannot turn a phone on its own, so this asks the browser for a
## landscape orientation lock and, when the browser refuses (it needs
## fullscreen on Safari and Firefox), turns the canvas 90 degrees with CSS.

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

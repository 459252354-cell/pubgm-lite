class_name TexturePostProcessor
extends RefCounted

# Implements Chapter 5.6: auto-crop/white-bg removal, 32px seamless feathering, height->normal
static func remove_white_background(img: Image, alpha_threshold: float = 240.0 / 255.0) -> Image:
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	for y in range(h):
		for x in range(w):
			var c := img.get_pixel(x, y)
			if c.r >= alpha_threshold and c.g >= alpha_threshold and c.b >= alpha_threshold:
				c.a = 0.0
				img.set_pixel(x, y, c)
	return img

static func make_seamless_tileable(img: Image, feather_px: int = 32) -> Image:
	var w := img.get_width()
	var h := img.get_height()
	var out := img.duplicate() as Image
	var hw := w / 2
	var hh := h / 2
	for y in range(h):
		for x in range(w):
			var sx := (x + hw) % w
			var sy := (y + hh) % h
			var dx := mini(x, w - 1 - x)
			var dy := mini(y, h - 1 - y)
			var edge := mini(dx, dy)
			if edge < feather_px:
				var t := float(edge) / float(feather_px)
				var c_orig := img.get_pixel(x, y)
				var c_shift := img.get_pixel(sx, sy)
				out.set_pixel(x, y, c_shift.lerp(c_orig, t))
	return out

static func derive_normal_from_albedo(img: Image, strength: float = 0.4) -> ImageTexture:
	var copy := img.duplicate() as Image
	copy.bump_map_to_normal_map(strength)
	return ImageTexture.create_from_image(copy)

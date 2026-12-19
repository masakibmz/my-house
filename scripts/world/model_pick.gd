extends RefCounted


# Test the exact pose of every batch, then the oriented bounds of each element.
# Empty window/railing gaps are intentionally pick-through.
static func hit(nodes, origin, ray):
	var best = INF
	var result = null
	for root in nodes.values():
		if not root.visible:
			continue
		for body in root.get_children():
			if not body.has_meta("recipe"):
				continue
			var recipe = body.get_meta("recipe")
			var inv = body.global_transform.affine_inverse()
			var o = inv * origin
			var v = inv.basis * ray
			if recipe.bounds.intersects_ray(o, v) == null:
				continue
			var dist = distance(recipe, o, v)
			if dist < best:
				best = dist
				result = root.get_meta("entry")
	return result


static func distance(recipe, o, v):
	if recipe.has("model"):
		return preload("res://scripts/art/workshop.gd").intersect(recipe.model, o, v)
	var best = INF
	var cube = AABB(-Vector3.ONE * .5, Vector3.ONE)
	for part in recipe.surfaces:
		if part[2].intersects_ray(o, v) == null:
			continue
		for b in part[3]:
			if b[0].intersects_ray(o, v) == null:
				continue
			var p = b[1] * o
			var dir = b[1].basis * v
			if recipe.override:
				if abs(dir.z) < .0001:
					continue
				var t = -p.z / dir.z
				var uv = p + t * dir
				var img = recipe.override[1]
				var ix = clampi(int((uv.x + .5) * img.get_width()), 0, img.get_width() - 1)
				var iy = clampi(int((.5 - uv.y) * img.get_height()), 0, img.get_height() - 1)
				if img.get_pixel(ix, iy).a > .42:
					best = minf(best, t)
			elif part[4] in ["ball", "bud", "orb"]:
				var dot = p.dot(dir)
				var sq = dir.length_squared()
				var discriminant = dot * dot - sq * (p.length_squared() - .25)
				if discriminant >= 0:
					best = minf(best, (-dot - sqrt(discriminant)) / sq)
			else:
				var local = cube.intersects_ray(p, dir)
				if local != null:
					best = minf(best, (local - p).dot(dir) / dir.length_squared())
	return best

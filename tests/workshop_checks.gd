extends RefCounted


static func run(game):
	var kit = game.kit
	var results = {}
	results["Lanterns, cedar porch and embankment loaded"] = (
		kit.workshop.fetch("revetment") != null
		and kit.model("lamp").has("model")
		and kit.model("swing").has("model")
		and kit.model("porch").has("model")
	)
	var bike = kit.model("cycle")
	if bike.has("model"):
		var on_hub = kit.workshop.intersect(bike.model, Vector3(.438, .274, 2.), Vector3.FORWARD)
		var gap = kit.workshop.intersect(bike.model, Vector3(.579, .297, 2.), Vector3.FORWARD)
		results["Bicycle hub selectable, opening between spokes clear"] = (
			on_hub < INF and gap == INF
		)
	var dye = kit.model("sakura", 2)
	results["Recoloured canopy shares baked geometry"] = (
		dye.has("model")
		and dye.model.mesh == kit.model("sakura").model.mesh
		and dye.finishes != kit.model("sakura").finishes
	)
	var street = game.builder.pieces
	var inside = true
	for part in street:
		inside = inside and abs(part.x) <= 22.5
	results["Demonstration pieces inside building limits"] = inside
	return results

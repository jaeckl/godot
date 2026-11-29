@warning_ignore_start("unsafe_cast", "unsafe_method_access", "unsafe_property_access")
@UserAnnotationMetaMark(order=9)
extends RefCounted

func test():
	var script := get_script() as GDScript
	print("has base ", AnnotationUtils.has_annotation(script, UserAnnotationBase))
	print("has mark ", AnnotationUtils.has_annotation(script, UserAnnotationMetaMark))
	print("has missing ", AnnotationUtils.has_annotation(script, UserAnnotationAlso))

	var base_entry: Dictionary = AnnotationUtils.get_annotation(script, UserAnnotationBase)
	print("base name ", base_entry["name"], " from_base ", base_entry["values"]["from_base"])

	var mark_entry: Dictionary = AnnotationUtils.get_annotation(script, UserAnnotationMetaMark)
	print("mark order ", mark_entry["values"]["order"])

	var base_obj: UserAnnotationBase = AnnotationUtils.get_annotation_initialized(script, UserAnnotationBase)
	print("init base ", base_obj != null, " ", base_obj.from_base)

	var seen: Array = []
	AnnotationUtils.for_each_annotation(UserAnnotationBase, script, func(name: StringName, values: Dictionary, _target: Variant) -> void:
		seen.append(str(name) + ":" + str(values.get("from_base", -1)))
	)
	print("each ", ",".join(seen))
@warning_ignore_restore("unsafe_cast", "unsafe_method_access", "unsafe_property_access")

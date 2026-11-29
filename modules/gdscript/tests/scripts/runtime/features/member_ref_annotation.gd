class_name MemberRefAnnotationHost
extends RefCounted

var gold := 7

@MemberRefAnnotation(from = MemberRefAnnotationHost::gold)
var gold_text := ""

func test():
	var script := get_script() as GDScript
	var values: Dictionary = script.get_annotations()["variables"]["gold_text"][0]["values"]
	var from_ref: MemberRef = values["from"]
	print(from_ref.as_string())
	print(from_ref.kind == MemberRef.KIND_PROPERTY)
	print(from_ref.owner_type_name)

class_name MemberRefOwner
extends RefCounted

const AMOUNT := 3
var gold := 12
signal flipped
func tick() -> void:
	pass

class Nested:
	var nested_value := 1

func test():
	var gold_ref: MemberRef = MemberRefOwner::gold
	print(gold_ref.owner_type_name)
	print(gold_ref.member_name)
	print(gold_ref.kind == MemberRef.KIND_PROPERTY)
	print(gold_ref.as_string())

	var tick_ref: MemberRef = MemberRefOwner::tick
	print(tick_ref.kind == MemberRef.KIND_METHOD)

	var signal_ref: MemberRef = MemberRefOwner::flipped
	print(signal_ref.kind == MemberRef.KIND_SIGNAL)

	var nested_ref: MemberRef = Nested::nested_value
	print(nested_ref.owner_type_name)
	print(nested_ref.member_name)

	var manual: MemberRef = MemberRef.create(&"MemberRefOwner", &"gold", MemberRef.KIND_PROPERTY)
	print(gold_ref.equals(manual))
	print(gold_ref.equals(tick_ref))

	# Value access still works beside :: references.
	print(MemberRefOwner.AMOUNT)

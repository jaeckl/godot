extends RefCounted

var gold := 1

func test():
	var instance := RefCounted.new()
	var bad = instance::get_class

extends RefCounted

const AMOUNT := 1

func test():
	var bad = RefCounted::NOTIFICATION_POSTINITIALIZE
	print(bad)

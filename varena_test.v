module varena

fn test_new() {
	mut a1 := new(8)!
	mut a2 := new(8)!
	assert voidptr(a1) != voidptr(a2)
}

fn test_alloc() {
	mut arena := new(111)!
	println(voidptr(arena.alloc(1)!))
	println(voidptr(arena.alloc(8)!))
}

fn test_nalloc() {
	mut arena := new(161)!
	println(voidptr(arena.nalloc(2)!))
	println(voidptr(arena.nalloc(111)!))
	println(voidptr(arena.nalloc(2)!))
	println(voidptr(arena.nalloc(2)!))
	println(arena.usage())
	arena.reset()
	println(arena.usage())
}

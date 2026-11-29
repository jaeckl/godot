/**************************************************************************/
/*  gdscript_member_ref.cpp                                               */
/**************************************************************************/
/*                         This file is part of:                          */
/*                             GODOT ENGINE                               */
/*                        https://godotengine.org                         */
/**************************************************************************/
/* Copyright (c) 2014-present Godot Engine contributors (see AUTHORS.md). */
/* Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur.                  */
/*                                                                        */
/* Permission is hereby granted, free of charge, to any person obtaining  */
/* a copy of this software and associated documentation files (the        */
/* "Software"), to deal in the Software without restriction, including    */
/* without limitation the rights to use, copy, modify, merge, publish,    */
/* distribute, sublicense, and/or sell copies of the Software, and to     */
/* permit persons to whom the Software is furnished to do so, subject to  */
/* the following conditions:                                              */
/*                                                                        */
/* The above copyright notice and this permission notice shall be         */
/* included in all copies or substantial portions of the Software.        */
/*                                                                        */
/* THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,        */
/* EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF     */
/* MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. */
/* IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY   */
/* CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT,   */
/* TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE      */
/* SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.                 */
/**************************************************************************/

#include "gdscript_member_ref.h"

#include "core/object/class_db.h"
#include "core/templates/hashfuncs.h"

Ref<MemberRef> MemberRef::create(const StringName &p_owner_type_name, const StringName &p_member_name, Kind p_kind) {
	Ref<MemberRef> ref;
	ref.instantiate();
	ref->owner_type_name = p_owner_type_name;
	ref->member_name = p_member_name;
	ref->kind = p_kind;
	return ref;
}

bool MemberRef::equals(const Ref<MemberRef> &p_other) const {
	if (p_other.is_null()) {
		return false;
	}
	return owner_type_name == p_other->owner_type_name && member_name == p_other->member_name && kind == p_other->kind;
}

uint32_t MemberRef::get_hash() const {
	uint32_t hash = hash_murmur3_one_32(owner_type_name.hash());
	hash = hash_murmur3_one_32(member_name.hash(), hash);
	hash = hash_murmur3_one_32((uint32_t)kind, hash);
	return hash_fmix32(hash);
}

String MemberRef::as_string() const {
	return vformat("%s::%s", String(owner_type_name), String(member_name));
}

String MemberRef::_to_string() {
	return as_string();
}

void MemberRef::_bind_methods() {
	ClassDB::bind_static_method("MemberRef", D_METHOD("create", "owner_type_name", "member_name", "kind"), &MemberRef::create);

	ClassDB::bind_method(D_METHOD("get_owner_type_name"), &MemberRef::get_owner_type_name);
	ClassDB::bind_method(D_METHOD("get_member_name"), &MemberRef::get_member_name);
	ClassDB::bind_method(D_METHOD("get_kind"), &MemberRef::get_kind);
	ClassDB::bind_method(D_METHOD("equals", "other"), &MemberRef::equals);
	ClassDB::bind_method(D_METHOD("get_hash"), &MemberRef::get_hash);
	ClassDB::bind_method(D_METHOD("as_string"), &MemberRef::as_string);

	ADD_PROPERTY(PropertyInfo(Variant::STRING_NAME, "owner_type_name"), "", "get_owner_type_name");
	ADD_PROPERTY(PropertyInfo(Variant::STRING_NAME, "member_name"), "", "get_member_name");
	ADD_PROPERTY(PropertyInfo(Variant::INT, "kind"), "", "get_kind");

	BIND_ENUM_CONSTANT(KIND_PROPERTY);
	BIND_ENUM_CONSTANT(KIND_METHOD);
	BIND_ENUM_CONSTANT(KIND_SIGNAL);
}

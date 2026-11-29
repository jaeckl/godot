/**************************************************************************/
/*  gdscript_member_ref.h                                                 */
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

#pragma once

#include "core/object/ref_counted.h"
#include "core/string/string_name.h"
#include "core/string/ustring.h"
#include "core/variant/type_info.h"

// Immutable compile-time / runtime handle for `ClassName::member`.
// This is a member identity, not a value load. Prefer this over string names
// for annotation attributes and framework dependency wiring.
class MemberRef : public RefCounted {
	GDCLASS(MemberRef, RefCounted);

public:
	enum Kind {
		KIND_PROPERTY = 0,
		KIND_METHOD = 1,
		KIND_SIGNAL = 2,
	};

private:
	StringName owner_type_name;
	StringName member_name;
	Kind kind = KIND_PROPERTY;

protected:
	static void _bind_methods();
	virtual String _to_string() override;

public:
	static Ref<MemberRef> create(const StringName &p_owner_type_name, const StringName &p_member_name, Kind p_kind);

	StringName get_owner_type_name() const { return owner_type_name; }
	StringName get_member_name() const { return member_name; }
	Kind get_kind() const { return kind; }

	bool equals(const Ref<MemberRef> &p_other) const;
	uint32_t get_hash() const;
	String as_string() const;
};

VARIANT_ENUM_CAST(MemberRef::Kind);

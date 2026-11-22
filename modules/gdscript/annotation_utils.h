/**************************************************************************/
/*  annotation_utils.h                                                    */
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

#include "core/object/object.h"

class GDScript;

// Read-time helpers for user GDScript annotations. Nothing here runs at script load.
class AnnotationUtils : public Object {
	GDCLASS(AnnotationUtils, Object);

	friend class GDScript;

protected:
	static void _bind_methods();

public:
	static Variant instantiate_annotation(const Variant &p_entry);
	static void for_each_annotation(const Ref<GDScript> &p_annotation_class, const Ref<GDScript> &p_script, const Variant &p_callback);
	static void for_each_annotation_initialized(const Ref<GDScript> &p_annotation_class, const Ref<GDScript> &p_script, const Variant &p_callback);
	static void for_each_annotation_in_bases(const Ref<GDScript> &p_annotation_class, const Ref<GDScript> &p_script, const Variant &p_callback);
	static void for_each_annotation_in_bases_initialized(const Ref<GDScript> &p_annotation_class, const Ref<GDScript> &p_script, const Variant &p_callback);
	static Variant get_annotation(const Ref<GDScript> &p_script, const Ref<GDScript> &p_annotation_class, const StringName &p_member = StringName(), const StringName &p_parameter = StringName());
	static Variant get_annotation_initialized(const Ref<GDScript> &p_script, const Ref<GDScript> &p_annotation_class, const StringName &p_member = StringName(), const StringName &p_parameter = StringName());
	static bool has_annotation(const Ref<GDScript> &p_script, const Ref<GDScript> &p_annotation_class, const StringName &p_member = StringName(), const StringName &p_parameter = StringName());
	static Variant get_annotation_values(const Ref<GDScript> &p_script, const Ref<GDScript> &p_annotation_class, const StringName &p_member = StringName(), const StringName &p_parameter = StringName());
	static Array find_annotated(const Ref<GDScript> &p_script, const Ref<GDScript> &p_annotation_class);
	static Array find_annotated_initialized(const Ref<GDScript> &p_script, const Ref<GDScript> &p_annotation_class);
};

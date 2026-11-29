/**************************************************************************/
/*  annotation_utils.cpp                                                  */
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

#include "annotation_utils.h"

#include "reflection_utils.h"
#include "core/object/class_db.h"
#include "core/templates/hash_set.h"
#include "gdscript.h"
#include "gdscript_cache.h"

struct AnnotationClass {
	Ref<GDScript> script;
	StringName class_name;
};

static Variant _mutable_annotation_container(const Variant &p_value) {
	if (p_value.get_type() == Variant::ARRAY) {
		Array copy = Array(p_value).duplicate(true);
		for (int i = 0; i < copy.size(); i++) {
			copy[i] = _mutable_annotation_container(copy[i]);
		}
		return copy;
	}
	if (p_value.get_type() == Variant::DICTIONARY) {
		Dictionary copy = Dictionary(p_value).duplicate(true);
		Array keys = copy.keys();
		for (int i = 0; i < keys.size(); i++) {
			const Variant key = keys[i];
			copy[key] = _mutable_annotation_container(copy[key]);
		}
		return copy;
	}
	return p_value;
}

static bool _extends_gdscript_annotation(const GDScript *p_script) {
	const StringName native = p_script->get_instance_base_type();
	return native == SNAME("GDScriptAnnotation") || ClassDB::is_parent_class(native, SNAME("GDScriptAnnotation"));
}

static String _qualified_script_name(const GDScript *p_script) {
	Vector<String> parts;
	const GDScript *current = p_script;
	while (current != nullptr) {
		StringName part = current->get_global_name();
		const bool global = part != StringName();
		if (!global) {
			part = current->get_local_name();
		}
		if (part == StringName()) {
			break;
		}
		parts.insert(0, String(part));
		if (global) {
			break;
		}
		current = current->get_owner_script();
	}
	return String(".").join(parts);
}

static bool _walk_annotation_subclasses(const Ref<GDScript> &p_root, const Vector<String> &p_parts, int p_start, Ref<GDScript> &r_script) {
	Ref<GDScript> current = p_root;
	for (int i = p_start; i < p_parts.size(); i++) {
		if (current.is_null()) {
			return false;
		}
		const HashMap<StringName, Ref<GDScript>> &subclasses = current->get_subclasses();
		HashMap<StringName, Ref<GDScript>>::ConstIterator found = subclasses.find(p_parts[i]);
		if (!found) {
			return false;
		}
		current = found->value;
	}
	if (current.is_null()) {
		return false;
	}
	r_script = current;
	return true;
}

static bool _finish_named_script(const Ref<GDScript> &p_script, const String &p_class_name, AnnotationClass &r_out, String &r_error) {
	if (p_script.is_null() || !p_script->is_script_valid()) {
		r_error = vformat(R"(Could not parse annotation class "%s".)", p_class_name);
		return false;
	}
	if (!_extends_gdscript_annotation(p_script.ptr())) {
		r_error = vformat(R"(Annotation class "%s" must extend "GDScriptAnnotation".)", p_class_name);
		return false;
	}
	r_out.script = p_script;
	r_out.class_name = p_class_name;
	return true;
}

static bool _resolve_named_class(const StringName &p_class_name, AnnotationClass &r_out, String &r_error, const GDScript *p_relative = nullptr) {
	const String full_name = String(p_class_name);
	if (full_name.contains(".")) {
		const Vector<String> parts = full_name.split(".");
		const String first = parts[0];
		if (ClassDB::class_exists(first) && !ScriptServer::is_global_class(first)) {
			r_error = vformat(R"(Annotation class "%s" must be a GDScript class.)", full_name);
			return false;
		}

		Ref<GDScript> leaf;
		if (ScriptServer::is_global_class(first)) {
			if (ScriptServer::get_global_class_language(first) != SNAME("GDScript")) {
				r_error = vformat(R"(Annotation class "%s" must be a GDScript class.)", full_name);
				return false;
			}
			Error load_error = OK;
			Ref<GDScript> root = GDScriptCache::get_full_script(ScriptServer::get_global_class_path(first), load_error);
			if (root.is_null() || load_error != OK || !root->is_script_valid() || !_walk_annotation_subclasses(root, parts, 1, leaf)) {
				r_error = vformat(R"(Unknown annotation class "%s".)", full_name);
				return false;
			}
		} else if (p_relative == nullptr || !_walk_annotation_subclasses(Ref<GDScript>(p_relative), parts, 0, leaf)) {
			r_error = vformat(R"(Unknown annotation class "%s".)", full_name);
			return false;
		}
		return _finish_named_script(leaf, full_name, r_out, r_error);
	}

	if (ClassDB::class_exists(p_class_name) && !ScriptServer::is_global_class(p_class_name)) {
		r_error = vformat(R"(Annotation class "%s" must be a GDScript class.)", p_class_name);
		return false;
	}
	if (!ScriptServer::is_global_class(p_class_name)) {
		r_error = vformat(R"(Unknown annotation class "%s".)", p_class_name);
		return false;
	}
	if (ScriptServer::get_global_class_language(p_class_name) != SNAME("GDScript")) {
		r_error = vformat(R"(Annotation class "%s" must be a GDScript class.)", p_class_name);
		return false;
	}

	Error load_error = OK;
	Ref<GDScript> script = GDScriptCache::get_full_script(ScriptServer::get_global_class_path(p_class_name), load_error);
	if (script.is_null() || load_error != OK || !script->is_script_valid()) {
		r_error = vformat(R"(Could not parse annotation class "%s".)", p_class_name);
		return false;
	}
	return _finish_named_script(script, full_name, r_out, r_error);
}

static bool _resolve_annotation_class(const Variant &p_annotation_class, AnnotationClass &r_out, String &r_error, const GDScript *p_relative = nullptr) {
	if (p_annotation_class.get_type() == Variant::OBJECT) {
		GDScript *script = Object::cast_to<GDScript>(p_annotation_class.operator Object *());
		if (script == nullptr) {
			r_error = "Annotation class must be a GDScript or a global class name.";
			return false;
		}
		const String qualified = _qualified_script_name(script);
		if (script->get_global_name() == StringName() && script->get_owner_script() == nullptr) {
			r_error = "Annotation class must have a class_name.";
			return false;
		}
		if (!script->is_script_valid()) {
			r_error = vformat(R"(Could not parse annotation class "%s".)", qualified);
			return false;
		}
		if (!_extends_gdscript_annotation(script)) {
			r_error = vformat(R"(Annotation class "%s" must extend "GDScriptAnnotation".)", qualified);
			return false;
		}
		r_out.script = script;
		r_out.class_name = qualified;
		return true;
	}

	if (p_annotation_class.get_type() == Variant::STRING || p_annotation_class.get_type() == Variant::STRING_NAME) {
		return _resolve_named_class(StringName(p_annotation_class), r_out, r_error, p_relative);
	}

	r_error = "Annotation class must be a GDScript or a global class name.";
	return false;
}

static bool _annotation_class_matches(const GDScript *p_entry_script, const GDScript *p_query) {
	const GDScript *current = p_entry_script;
	while (current != nullptr) {
		if (current == p_query) {
			return true;
		}
		Ref<GDScript> base = current->get_base();
		current = base.ptr();
	}
	return false;
}

static StringName _entry_cache_key(const StringName &p_class_name, const GDScript *p_relative) {
	if (p_relative == nullptr || !String(p_class_name).contains(".")) {
		return p_class_name;
	}
	const Vector<String> parts = String(p_class_name).split(".");
	if (ScriptServer::is_global_class(parts[0])) {
		return p_class_name;
	}
	return StringName(itos(p_relative->get_instance_id()) + "::" + String(p_class_name));
}

static bool _resolve_entry_class(const StringName &p_class_name, const GDScript *p_relative, HashMap<StringName, AnnotationClass> &r_cache, AnnotationClass &r_out, String &r_error) {
	const StringName cache_key = _entry_cache_key(p_class_name, p_relative);
	if (AnnotationClass *cached = r_cache.getptr(cache_key)) {
		r_out = *cached;
		return true;
	}
	if (!_resolve_named_class(p_class_name, r_out, r_error, p_relative)) {
		return false;
	}
	r_cache.insert(cache_key, r_out);
	return true;
}

enum AnnotationPlace {
	PLACE_SCRIPT,
	PLACE_VARIABLE,
	PLACE_FUNCTION,
	PLACE_PARAMETER,
};

static Variant _reflection_target(const GDScript *p_script, AnnotationPlace p_place, const StringName &p_member, const StringName &p_parameter) {
	Ref<GDScript> script(p_script);
	switch (p_place) {
		case PLACE_SCRIPT:
			return ReflectionUtils::get_script_info(script);
		case PLACE_VARIABLE:
			return ReflectionUtils::get_variable_info(script, p_member);
		case PLACE_FUNCTION:
			return ReflectionUtils::get_function_info(script, p_member);
		case PLACE_PARAMETER:
			return ReflectionUtils::get_parameter_info(script, p_member, p_parameter);
	}
	return Variant();
}

static bool _call_annotation_callback(const Callable &p_callback, const StringName &p_name, const Dictionary &p_values, const Variant &p_target, String &r_error) {
	const Variant name = p_name;
	const Variant values = p_values;
	const Variant *args[3] = { &name, &values, &p_target };
	Callable::CallError call_error;
	Variant return_value;
	p_callback.callp(args, 3, return_value, call_error);
	if (call_error.error != Callable::CallError::CALL_OK) {
		r_error = Variant::get_call_error_text("for_each_annotation", args, 3, call_error);
		return false;
	}
	return true;
}

static bool _call_initialized_callback(const Callable &p_callback, const Variant &p_object, const Variant &p_target, String &r_error) {
	const Variant *args[2] = { &p_object, &p_target };
	Callable::CallError call_error;
	Variant return_value;
	p_callback.callp(args, 2, return_value, call_error);
	if (call_error.error != Callable::CallError::CALL_OK) {
		r_error = Variant::get_call_error_text("for_each_annotation_initialized", args, 2, call_error);
		return false;
	}
	return true;
}

static bool _entry_matches_query(const AnnotationClass &p_entry_class, const GDScript *p_query, HashMap<StringName, AnnotationClass> &r_cache, Dictionary *r_meta_entry, String &r_error);
static Dictionary _reported_entry(const Dictionary &p_applied, const StringName &p_applied_name, const Dictionary &p_meta_entry, const GDScript *p_query);

static bool _each_entries(const Array &p_entries, const GDScript *p_script, AnnotationPlace p_place, const StringName &p_member, const StringName &p_parameter, const GDScript *p_query, const Callable *p_callback, Array *r_found, bool p_instantiate, HashMap<StringName, AnnotationClass> &r_cache, String &r_error) {
	for (int i = 0; i < p_entries.size(); i++) {
		Dictionary entry = p_entries[i];
		StringName entry_name = entry["name"];
		AnnotationClass entry_class;
		if (!_resolve_entry_class(entry_name, p_script, r_cache, entry_class, r_error)) {
			return false;
		}
		Dictionary meta_entry;
		if (!_entry_matches_query(entry_class, p_query, r_cache, &meta_entry, r_error)) {
			if (!r_error.is_empty()) {
				return false;
			}
			continue;
		}
		const Dictionary reported = _reported_entry(entry, entry_name, meta_entry, p_query);
		const StringName report_name = reported["name"];
		const Dictionary report_values = reported["values"];
		const bool need_target = p_callback != nullptr || !p_instantiate;
		Variant target;
		if (need_target) {
			target = _reflection_target(p_script, p_place, p_member, p_parameter);
			if (target.get_type() != Variant::OBJECT) {
				r_error = "Annotation reflection target is missing.";
				return false;
			}
		}
		Variant object;
		if (p_instantiate) {
			Dictionary entry_copy;
			entry_copy["name"] = report_name;
			entry_copy["values"] = report_values;
			object = AnnotationUtils::instantiate_annotation(entry_copy);
			if (object.get_type() != Variant::OBJECT) {
				// instantiate_annotation already reported the failure.
				r_error = String();
				return false;
			}
		}
		if (r_found != nullptr) {
			r_found->push_back(p_instantiate ? object : Variant(target));
		}
		if (p_callback == nullptr) {
			continue;
		}
		if (p_instantiate) {
			if (!_call_initialized_callback(*p_callback, object, target, r_error)) {
				return false;
			}
		} else if (!_call_annotation_callback(*p_callback, report_name, report_values, target, r_error)) {
			return false;
		}
	}
	return true;
}

static bool _as_array(const Variant &p_value, Array &r_array) {
	if (p_value.get_type() != Variant::ARRAY) {
		return false;
	}
	r_array = p_value;
	return true;
}

static void _script_header_entries(const GDScript *p_script, Array &r_entries) {
	if (p_script == nullptr) {
		return;
	}
	const Dictionary annotations = p_script->get_annotations();
	if (annotations.has("script")) {
		_as_array(annotations["script"], r_entries);
	}
}

// True when p_annotation_type's script header carries p_query (directly or through
// further meta-annotations). Fills r_meta_entry with that header entry when set.
// Marks on the annotation *type* compose onto every use site (Spring-style).
static bool _meta_carries(const GDScript *p_annotation_type, const GDScript *p_query, HashMap<StringName, AnnotationClass> &r_cache, HashSet<ObjectID> &r_visiting, Dictionary *r_meta_entry, String &r_error) {
	if (p_annotation_type == nullptr || p_query == nullptr) {
		return false;
	}
	const ObjectID id = p_annotation_type->get_instance_id();
	if (r_visiting.has(id)) {
		return false;
	}
	r_visiting.insert(id);

	Array headers;
	_script_header_entries(p_annotation_type, headers);
	for (int i = 0; i < headers.size(); i++) {
		Dictionary entry = headers[i];
		const StringName entry_name = entry["name"];
		AnnotationClass entry_class;
		if (!_resolve_entry_class(entry_name, p_annotation_type, r_cache, entry_class, r_error)) {
			r_visiting.erase(id);
			return false;
		}
		if (_annotation_class_matches(entry_class.script.ptr(), p_query)) {
			if (r_meta_entry != nullptr) {
				Dictionary copy;
				copy["name"] = entry_name;
				copy["values"] = entry["values"];
				*r_meta_entry = copy;
			}
			r_visiting.erase(id);
			return true;
		}
		Dictionary nested;
		if (_meta_carries(entry_class.script.ptr(), p_query, r_cache, r_visiting, r_meta_entry != nullptr ? &nested : nullptr, r_error)) {
			if (r_meta_entry != nullptr) {
				*r_meta_entry = nested;
			}
			r_visiting.erase(id);
			return true;
		}
		if (!r_error.is_empty()) {
			r_visiting.erase(id);
			return false;
		}
	}
	r_visiting.erase(id);
	return false;
}

static bool _entry_matches_query(const AnnotationClass &p_entry_class, const GDScript *p_query, HashMap<StringName, AnnotationClass> &r_cache, Dictionary *r_meta_entry, String &r_error) {
	if (_annotation_class_matches(p_entry_class.script.ptr(), p_query)) {
		if (r_meta_entry != nullptr) {
			r_meta_entry->clear();
		}
		return true;
	}
	HashSet<ObjectID> visiting;
	return _meta_carries(p_entry_class.script.ptr(), p_query, r_cache, visiting, r_meta_entry, r_error);
}

static Dictionary _reported_entry(const Dictionary &p_applied, const StringName &p_applied_name, const Dictionary &p_meta_entry, const GDScript *p_query) {
	if (p_meta_entry.is_empty()) {
		Dictionary copy;
		copy["name"] = p_applied_name;
		copy["values"] = p_applied["values"];
		return copy;
	}
	Dictionary copy = p_meta_entry.duplicate(true);
	const StringName query_name = p_query != nullptr ? p_query->get_global_name() : StringName();
	if (query_name != StringName()) {
		copy["name"] = query_name;
	}
	return copy;
}

static bool _walk_script(const GDScript *p_script, const GDScript *p_query, const Callable *p_callback, Array *r_found, bool p_instantiate, HashMap<StringName, AnnotationClass> &r_cache, String &r_error) {
	const Dictionary annotations = p_script->get_annotations();

	if (annotations.has("script")) {
		Array entries;
		if (_as_array(annotations["script"], entries)) {
			if (!_each_entries(entries, p_script, PLACE_SCRIPT, StringName(), StringName(), p_query, p_callback, r_found, p_instantiate, r_cache, r_error)) {
				return false;
			}
		}
	}

	if (annotations.has("variables")) {
		Dictionary variables = annotations["variables"];
		Array members = variables.keys();
		for (int i = 0; i < members.size(); i++) {
			StringName member = members[i];
			Array entries;
			if (!_as_array(variables[member], entries)) {
				continue;
			}
			if (!_each_entries(entries, p_script, PLACE_VARIABLE, member, StringName(), p_query, p_callback, r_found, p_instantiate, r_cache, r_error)) {
				return false;
			}
		}
	}

	if (annotations.has("functions")) {
		Dictionary functions = annotations["functions"];
		Array members = functions.keys();
		for (int i = 0; i < members.size(); i++) {
			StringName member = members[i];
			Array entries;
			if (!_as_array(functions[member], entries)) {
				continue;
			}
			if (!_each_entries(entries, p_script, PLACE_FUNCTION, member, StringName(), p_query, p_callback, r_found, p_instantiate, r_cache, r_error)) {
				return false;
			}
		}
	}

	if (annotations.has("parameters")) {
		Dictionary parameters = annotations["parameters"];
		Array functions = parameters.keys();
		for (int i = 0; i < functions.size(); i++) {
			StringName function_name = functions[i];
			Dictionary parameter_map = parameters[function_name];
			Array parameter_names = parameter_map.keys();
			for (int j = 0; j < parameter_names.size(); j++) {
				StringName parameter = parameter_names[j];
				Array entries;
				if (!_as_array(parameter_map[parameter], entries)) {
					continue;
				}
				if (!_each_entries(entries, p_script, PLACE_PARAMETER, function_name, parameter, p_query, p_callback, r_found, p_instantiate, r_cache, r_error)) {
					return false;
				}
			}
		}
	}

	return true;
}

static bool _prepare_callback(const Variant &p_callback, Callable &r_callback, String &r_error) {
	if (p_callback.get_type() != Variant::CALLABLE) {
		r_error = "Annotation callback is not callable.";
		return false;
	}
	r_callback = p_callback;
	if (!r_callback.is_valid()) {
		r_error = "Annotation callback is not callable.";
		return false;
	}
	return true;
}

static bool _entries_for_target(const Dictionary &p_annotations, const StringName &p_member, const StringName &p_parameter, Array &r_entries, String &r_error) {
	if (p_parameter != StringName()) {
		if (p_member == StringName()) {
			r_error = "Annotation parameter lookup requires a member name.";
			return false;
		}
		if (!p_annotations.has("parameters")) {
			return true;
		}
		Dictionary parameters = p_annotations["parameters"];
		if (!parameters.has(p_member)) {
			return true;
		}
		Dictionary parameter_map = parameters[p_member];
		if (!parameter_map.has(p_parameter)) {
			return true;
		}
		_as_array(parameter_map[p_parameter], r_entries);
		return true;
	}

	if (p_member == StringName()) {
		if (p_annotations.has("script")) {
			_as_array(p_annotations["script"], r_entries);
		}
		return true;
	}

	if (p_annotations.has("variables")) {
		Dictionary variables = p_annotations["variables"];
		if (variables.has(p_member)) {
			_as_array(variables[p_member], r_entries);
			return true;
		}
	}
	if (p_annotations.has("functions")) {
		Dictionary functions = p_annotations["functions"];
		if (functions.has(p_member)) {
			_as_array(functions[p_member], r_entries);
		}
	}
	return true;
}

static Variant _first_match(const Array &p_entries, const GDScript *p_owner, const GDScript *p_query, HashMap<StringName, AnnotationClass> &r_cache, String &r_error) {
	for (int i = 0; i < p_entries.size(); i++) {
		Dictionary entry = p_entries[i];
		StringName entry_name = entry["name"];
		AnnotationClass entry_class;
		if (!_resolve_entry_class(entry_name, p_owner, r_cache, entry_class, r_error)) {
			return Variant();
		}
		Dictionary meta_entry;
		if (!_entry_matches_query(entry_class, p_query, r_cache, &meta_entry, r_error)) {
			if (!r_error.is_empty()) {
				return Variant();
			}
			continue;
		}
		return _reported_entry(entry, entry_name, meta_entry, p_query);
	}
	r_error = String();
	return Variant();
}

void AnnotationUtils::_bind_methods() {
	ClassDB::bind_static_method(get_class_static(), D_METHOD("instantiate_annotation", "entry"), &AnnotationUtils::instantiate_annotation);
	ClassDB::bind_static_method(get_class_static(), D_METHOD("for_each_annotation", "annotation_class", "script", "callback"), &AnnotationUtils::for_each_annotation);
	ClassDB::bind_static_method(get_class_static(), D_METHOD("for_each_annotation_in_bases", "annotation_class", "script", "callback"), &AnnotationUtils::for_each_annotation_in_bases);
	ClassDB::bind_static_method(get_class_static(), D_METHOD("get_annotation", "script", "annotation_class", "member", "parameter"), &AnnotationUtils::get_annotation, DEFVAL(StringName()), DEFVAL(StringName()));
	ClassDB::bind_static_method(get_class_static(), D_METHOD("has_annotation", "script", "annotation_class", "member", "parameter"), &AnnotationUtils::has_annotation, DEFVAL(StringName()), DEFVAL(StringName()));
	ClassDB::bind_static_method(get_class_static(), D_METHOD("get_annotation_values", "script", "annotation_class", "member", "parameter"), &AnnotationUtils::get_annotation_values, DEFVAL(StringName()), DEFVAL(StringName()));
	ClassDB::bind_static_method(get_class_static(), D_METHOD("find_annotated_elements", "script", "annotation_class"), &AnnotationUtils::find_annotated_elements);
	ClassDB::bind_static_method(get_class_static(), D_METHOD("find_annotations", "script", "annotation_class"), &AnnotationUtils::find_annotations);
	ClassDB::bind_static_method(get_class_static(), D_METHOD("for_each_annotation_in_bases_initialized", "annotation_class", "script", "callback"), &AnnotationUtils::for_each_annotation_in_bases_initialized);
	ClassDB::bind_static_method(get_class_static(), D_METHOD("for_each_annotation_initialized", "annotation_class", "script", "callback"), &AnnotationUtils::for_each_annotation_initialized);
	ClassDB::bind_static_method(get_class_static(), D_METHOD("get_annotation_initialized", "script", "annotation_class", "member", "parameter"), &AnnotationUtils::get_annotation_initialized, DEFVAL(StringName()), DEFVAL(StringName()));
}

Variant AnnotationUtils::instantiate_annotation(const Variant &p_entry) {
	if (p_entry.get_type() != Variant::DICTIONARY) {
		ERR_FAIL_V_MSG(Variant(), "Annotation entry must be a Dictionary with \"name\" and \"values\".");
	}
	const Dictionary entry = p_entry;
	if (!entry.has("name") || !entry.has("values")) {
		ERR_FAIL_V_MSG(Variant(), "Annotation entry must be a Dictionary with \"name\" and \"values\".");
	}
	const Variant name_value = entry["name"];
	const Variant values_value = entry["values"];
	if ((name_value.get_type() != Variant::STRING && name_value.get_type() != Variant::STRING_NAME) || values_value.get_type() != Variant::DICTIONARY) {
		ERR_FAIL_V_MSG(Variant(), "Annotation entry must be a Dictionary with \"name\" and \"values\".");
	}

	const StringName class_name = name_value;
	AnnotationClass annotation_class;
	String error;
	if (!_resolve_named_class(class_name, annotation_class, error)) {
		ERR_FAIL_V_MSG(Variant(), error);
	}
	if (annotation_class.script->is_abstract()) {
		ERR_FAIL_V_MSG(Variant(), vformat(R"(Annotation class "%s" is abstract.)", class_name));
	}

	Ref<RefCounted> owner;
	owner.instantiate();
	GDScript *script = annotation_class.script.ptr();
	GDScriptInstance *instance = script->_create_annotation_instance(owner.ptr());
	if (instance == nullptr) {
		ERR_FAIL_V_MSG(Variant(), vformat(R"(Could not parse annotation class "%s".)", class_name));
	}

	const Dictionary values = values_value;
	Array keys = values.keys();
	for (int i = 0; i < keys.size(); i++) {
		const Variant key = keys[i];
		if (key.get_type() != Variant::STRING && key.get_type() != Variant::STRING_NAME) {
			owner.unref();
			ERR_FAIL_V_MSG(Variant(), vformat(R"(Annotation "%s" has no attribute "%s".)", class_name, key));
		}
		const StringName attribute = key;
		if (!script->member_indices.has(attribute)) {
			owner.unref();
			ERR_FAIL_V_MSG(Variant(), vformat(R"(Annotation "%s" has no attribute "%s".)", class_name, attribute));
		}
		const GDScript::MemberInfo &member = script->member_indices[attribute];
		const Variant value = values[key];
		if (member.data_type.has_type() && !member.data_type.is_type(value)) {
			owner.unref();
			ERR_FAIL_V_MSG(Variant(), vformat(R"(Invalid type for annotation attribute "%s".)", attribute));
		}
		instance->write_member_raw(member.index, _mutable_annotation_container(value));
	}
	return owner;
}

void AnnotationUtils::for_each_annotation(const Variant &p_annotation_class, const Ref<GDScript> &p_script, const Variant &p_callback) {
	ERR_FAIL_COND_MSG(p_script.is_null(), "Annotation script must be a GDScript.");
	AnnotationClass query;
	String error;
	if (!_resolve_annotation_class(p_annotation_class, query, error, p_script.ptr())) {
		ERR_FAIL_MSG(error);
	}
	Callable callback;
	if (!_prepare_callback(p_callback, callback, error)) {
		ERR_FAIL_MSG(error);
	}
	HashMap<StringName, AnnotationClass> cache;
	if (!_walk_script(p_script.ptr(), query.script.ptr(), &callback, nullptr, false, cache, error)) {
		ERR_FAIL_MSG(error);
	}
}

void AnnotationUtils::for_each_annotation_in_bases(const Variant &p_annotation_class, const Ref<GDScript> &p_script, const Variant &p_callback) {
	ERR_FAIL_COND_MSG(p_script.is_null(), "Annotation script must be a GDScript.");
	AnnotationClass query;
	String error;
	if (!_resolve_annotation_class(p_annotation_class, query, error, p_script.ptr())) {
		ERR_FAIL_MSG(error);
	}
	Callable callback;
	if (!_prepare_callback(p_callback, callback, error)) {
		ERR_FAIL_MSG(error);
	}

	HashMap<StringName, AnnotationClass> cache;
	Ref<GDScript> base = p_script->get_base();
	while (base.is_valid()) {
		if (!_walk_script(base.ptr(), query.script.ptr(), &callback, nullptr, false, cache, error)) {
			ERR_FAIL_MSG(error);
		}
		base = base->get_base();
	}
}

Variant AnnotationUtils::get_annotation(const Ref<GDScript> &p_script, const Variant &p_annotation_class, const StringName &p_member, const StringName &p_parameter) {
	ERR_FAIL_COND_V_MSG(p_script.is_null(), Variant(), "Annotation script must be a GDScript.");
	AnnotationClass query;
	String error;
	if (!_resolve_annotation_class(p_annotation_class, query, error, p_script.ptr())) {
		ERR_FAIL_V_MSG(Variant(), error);
	}
	Array entries;
	if (!_entries_for_target(p_script->get_annotations(), p_member, p_parameter, entries, error)) {
		ERR_FAIL_V_MSG(Variant(), error);
	}
	HashMap<StringName, AnnotationClass> cache;
	Variant match = _first_match(entries, p_script.ptr(), query.script.ptr(), cache, error);
	if (!error.is_empty()) {
		ERR_FAIL_V_MSG(Variant(), error);
	}
	return match;
}

bool AnnotationUtils::has_annotation(const Ref<GDScript> &p_script, const Variant &p_annotation_class, const StringName &p_member, const StringName &p_parameter) {
	Variant match = get_annotation(p_script, p_annotation_class, p_member, p_parameter);
	return match.get_type() == Variant::DICTIONARY;
}

Variant AnnotationUtils::get_annotation_values(const Ref<GDScript> &p_script, const Variant &p_annotation_class, const StringName &p_member, const StringName &p_parameter) {
	Variant match = get_annotation(p_script, p_annotation_class, p_member, p_parameter);
	if (match.get_type() != Variant::DICTIONARY) {
		return Variant();
	}
	return Dictionary(match)["values"];
}

Array AnnotationUtils::find_annotated_elements(const Ref<GDScript> &p_script, const Variant &p_annotation_class) {
	ERR_FAIL_COND_V_MSG(p_script.is_null(), Array(), "Annotation script must be a GDScript.");
	AnnotationClass query;
	String error;
	if (!_resolve_annotation_class(p_annotation_class, query, error, p_script.ptr())) {
		ERR_FAIL_V_MSG(Array(), error);
	}

	Array found;
	HashMap<StringName, AnnotationClass> cache;
	if (!_walk_script(p_script.ptr(), query.script.ptr(), nullptr, &found, false, cache, error)) {
		ERR_FAIL_V_MSG(Array(), error);
	}
	return found;
}

static bool _finish_initialized_walk(bool p_ok, const String &p_error) {
	if (p_ok) {
		return true;
	}
	if (!p_error.is_empty()) {
		ERR_FAIL_V_MSG(false, p_error);
	}
	return false;
}

void AnnotationUtils::for_each_annotation_initialized(const Variant &p_annotation_class, const Ref<GDScript> &p_script, const Variant &p_callback) {
	ERR_FAIL_COND_MSG(p_script.is_null(), "Annotation script must be a GDScript.");
	AnnotationClass query;
	String error;
	if (!_resolve_annotation_class(p_annotation_class, query, error, p_script.ptr())) {
		ERR_FAIL_MSG(error);
	}
	Callable callback;
	if (!_prepare_callback(p_callback, callback, error)) {
		ERR_FAIL_MSG(error);
	}
	HashMap<StringName, AnnotationClass> cache;
	if (!_finish_initialized_walk(_walk_script(p_script.ptr(), query.script.ptr(), &callback, nullptr, true, cache, error), error)) {
		return;
	}
}

void AnnotationUtils::for_each_annotation_in_bases_initialized(const Variant &p_annotation_class, const Ref<GDScript> &p_script, const Variant &p_callback) {
	ERR_FAIL_COND_MSG(p_script.is_null(), "Annotation script must be a GDScript.");
	AnnotationClass query;
	String error;
	if (!_resolve_annotation_class(p_annotation_class, query, error, p_script.ptr())) {
		ERR_FAIL_MSG(error);
	}
	Callable callback;
	if (!_prepare_callback(p_callback, callback, error)) {
		ERR_FAIL_MSG(error);
	}

	HashMap<StringName, AnnotationClass> cache;
	Ref<GDScript> base = p_script->get_base();
	while (base.is_valid()) {
		if (!_finish_initialized_walk(_walk_script(base.ptr(), query.script.ptr(), &callback, nullptr, true, cache, error), error)) {
			return;
		}
		base = base->get_base();
	}
}

Variant AnnotationUtils::get_annotation_initialized(const Ref<GDScript> &p_script, const Variant &p_annotation_class, const StringName &p_member, const StringName &p_parameter) {
	Variant entry = get_annotation(p_script, p_annotation_class, p_member, p_parameter);
	if (entry.get_type() != Variant::DICTIONARY) {
		return Variant();
	}
	return instantiate_annotation(entry);
}

Array AnnotationUtils::find_annotations(const Ref<GDScript> &p_script, const Variant &p_annotation_class) {
	ERR_FAIL_COND_V_MSG(p_script.is_null(), Array(), "Annotation script must be a GDScript.");
	AnnotationClass query;
	String error;
	if (!_resolve_annotation_class(p_annotation_class, query, error, p_script.ptr())) {
		ERR_FAIL_V_MSG(Array(), error);
	}

	Array found;
	HashMap<StringName, AnnotationClass> cache;
	if (!_walk_script(p_script.ptr(), query.script.ptr(), nullptr, &found, true, cache, error)) {
		if (!error.is_empty()) {
			ERR_FAIL_V_MSG(Array(), error);
		}
		return Array();
	}
	return found;
}

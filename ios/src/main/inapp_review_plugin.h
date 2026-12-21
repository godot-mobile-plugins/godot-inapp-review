//
// © 2024-present https://github.com/cengiz-pz
//
#pragma once

#include "core/object/class_db.h"
#include "core/object/object.h"

extern String const REVIEW_INFO_GENERATED_SIGNAL;
extern String const REVIEW_INFO_GENERATION_FAILED_SIGNAL;
extern String const REVIEW_FLOW_LAUNCHED_SIGNAL;
extern String const REVIEW_FLOW_LAUNCH_FAILED_SIGNAL;

// Notes for plugin authors targeting Godot 4.8+:
// - GDCLASS types are no longer copy-assignable (the macro deletes operator=).
//   Keep engine objects behind pointers, as this singleton does; never assign one
//   Object-derived instance to another.
// - The memdelete_notnull() macro was removed. memdelete() now ignores nullptr,
//   so guard with a plain null check or call memdelete() directly.
class InappReviewPlugin : public Object {
	GDCLASS(InappReviewPlugin, Object);

	static void _bind_methods();

public:
	void generate_review_info();
	void launch_review_flow();
	void get_app_review_url();

	InappReviewPlugin();
	~InappReviewPlugin();
};

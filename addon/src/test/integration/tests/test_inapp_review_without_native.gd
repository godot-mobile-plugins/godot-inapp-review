#
# Copyright (c) 2026-present Godot Mobile Plugins (https://github.com/godot-mobile-plugins)
#

# Checks how the InappReview node behaves when the mobile (Android/iOS) part of the plugin is
# missing, as on a desktop build: it must report the missing singleton and fail safely. The tests
# run on a Godot editor build, like a project run from the editor, so the missing singleton is
# reported as a warning; exported builds report it as an error.
#
# The last tests replace the native singleton with FakeSingleton to check that the node forwards
# method calls to it and re-emits its signals.
extends IntegrationTest

const SINGLETON_NAME: String = "InappReviewPlugin"
const NOT_INITIALIZED: String = "InappReviewPlugin plugin not initialized"

# Signal names emitted by the Android and iOS plugins, and their argument counts
const NATIVE_SIGNALS: Dictionary = {
	"review_info_generated": 0,
	"review_info_generation_failed": 0,
	"review_flow_launched": 0,
	"review_flow_launch_failed": 0,
	"app_review_url_ready": 1,
	"get_app_review_url_failed": 0,
}

const METHODS: Array[String] = ["generate_review_info", "launch_review_flow", "get_app_review_url"]


# Stands in for the native singleton: declares the native signals and records method calls
class FakeSingleton:
	extends Object

	signal review_info_generated
	signal review_info_generation_failed
	signal review_flow_launched
	signal review_flow_launch_failed
	signal app_review_url_ready(url: String)
	signal get_app_review_url_failed

	var calls: Array[String] = []

	func generate_review_info() -> void:
		calls.append("generate_review_info")

	func launch_review_flow() -> void:
		calls.append("launch_review_flow")

	func get_app_review_url() -> void:
		calls.append("get_app_review_url")


var _node: InappReview
var _fake: FakeSingleton


func before_each() -> void:
	_node = InappReview.new()


func after_each() -> void:
	if is_instance_valid(_node):
		_node.free()
	_node = null
	if is_instance_valid(_fake):
		_fake.free()
	_fake = null


func test_native_singleton_is_not_available() -> void:
	assert_false(Engine.has_singleton(SINGLETON_NAME), "no native plugin is expected in headless desktop Godot")


func test_ready_warns_about_missing_singleton() -> void:
	await _add_node()


func test_methods_fail_safely_without_native_plugin() -> void:
	await _add_node()
	for __method: String in METHODS:
		_node.call(__method)
	expect_error(NOT_INITIALIZED, METHODS.size())


func test_application_resumed_retries_singleton_lookup() -> void:
	await _add_node()
	_node.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	expect_warning("%s singleton not found on this platform!" % SINGLETON_NAME)


func test_signals_are_declared() -> void:
	for __name: String in NATIVE_SIGNALS:
		assert_true(_node.has_signal(__name), "%s signal must exist" % __name)
		for __signal in _node.get_signal_list():
			if __signal.name == __name:
				assert_eq(__signal.args.size(), NATIVE_SIGNALS[__name], "%s argument count" % __name)
	var __url_args: Array = _signal_args("app_review_url_ready")
	if __url_args.size() == 1:
		assert_eq(__url_args[0].type, TYPE_STRING, "app_review_url_ready argument must be a String")


func test_signal_name_constants_match_native_names() -> void:
	var __constants: Array = [
		InappReview.SIGNAL_NAME_REVIEW_INFO_GENERATED,
		InappReview.SIGNAL_NAME_REVIEW_INFO_GENERATION_FAILED,
		InappReview.SIGNAL_NAME_REVIEW_FLOW_LAUNCHED,
		InappReview.SIGNAL_NAME_REVIEW_FLOW_LAUNCH_FAILED,
		InappReview.SIGNAL_NAME_APP_REVIEW_URL_READY,
		InappReview.SIGNAL_NAME_GET_APP_REVIEW_URL_FAILED,
	]
	assert_eq(__constants, NATIVE_SIGNALS.keys())


func test_methods_forward_to_native_singleton() -> void:
	_use_fake_singleton()
	for __method: String in METHODS:
		_node.call(__method)
	assert_eq(_fake.calls, METHODS)


func test_native_signals_are_re_emitted() -> void:
	_use_fake_singleton()
	var __received: Array = []
	for __name: String in NATIVE_SIGNALS:
		_node.connect(__name, func(...a_args: Array) -> void: __received.append([__name, a_args]))
	for __name: String in NATIVE_SIGNALS:
		if __name == "app_review_url_ready":
			_fake.emit_signal(__name, "https://apps.apple.com/app/id123")
		else:
			_fake.emit_signal(__name)
	assert_eq(__received.size(), NATIVE_SIGNALS.size(), "every native signal must be re-emitted")
	for __entry: Array in __received:
		if __entry[0] == "app_review_url_ready":
			assert_eq(__entry[1], ["https://apps.apple.com/app/id123"], "the URL must be passed on")


func _add_node() -> void:
	tree.root.add_child(_node)
	await wait_frames()
	expect_warning("%s singleton not found on this platform!" % SINGLETON_NAME)


func _use_fake_singleton() -> void:
	_fake = FakeSingleton.new()
	_node._plugin_singleton = _fake
	_node._connect_signals()


func _signal_args(a_name: String) -> Array:
	for __signal in _node.get_signal_list():
		if __signal.name == a_name:
			return __signal.args
	return []

//
// © 2024-present https://github.com/cengiz-pz
//
#import <Foundation/Foundation.h>

#import "inapp_review_plugin_bootstrap.h"

#import "core/config/engine.h"
#import "inapp_review_plugin.h"

// Hooking the iOS application delegate (Godot 4.8+):
// Plugins that need UIApplicationDelegate / UIWindowSceneDelegate callbacks register a
// service object with the engine's delegate. On Godot 4.8 the header and class were
// renamed; include "drivers/apple_embedded/godot_app_delegate_apple_embedded.h" and
// call [GDTAppDelegate addService:myService] (4.7 used "godot_app_delegate.h" and
// GDTApplicationDelegate). Register the service from the init function below.

InappReviewPlugin *inapp_review_plugin;

void inapp_review_plugin_init() {
	NSLog(@"InappReviewPlugin: Initializing plugin at timestamp: %f", [[NSDate date] timeIntervalSince1970]);
	inapp_review_plugin = memnew(InappReviewPlugin);
	Engine::get_singleton()->add_singleton(Engine::Singleton("InappReviewPlugin", inapp_review_plugin));
	NSLog(@"InappReviewPlugin: Singleton registered");
}

void inapp_review_plugin_deinit() {
	NSLog(@"InappReviewPlugin: Deinitializing plugin");
	if (inapp_review_plugin) {
		memdelete(inapp_review_plugin);
		inapp_review_plugin = nullptr;
	}
}

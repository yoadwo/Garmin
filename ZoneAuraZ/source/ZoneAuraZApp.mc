import Toybox.Application;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class ZoneAuraZApp extends Application.AppBase {

    function initialize() {
        System.println("[ZoneAuraZ] App.initialize");
        AppBase.initialize();
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {
        System.println("[ZoneAuraZ] App.onStart");
    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
        System.println("[ZoneAuraZ] App.onStop");
    }

    // Return the initial view of your application here
    function getInitialView() as [Views] or [Views, InputDelegates] {
        System.println("[ZoneAuraZ] App.getInitialView");
        return [ new ZoneAuraZView() ];
    }

}

function getApp() as ZoneAuraZApp {
    return Application.getApp() as ZoneAuraZApp;
}
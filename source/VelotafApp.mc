import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class VelotafApp extends Application.AppBase {

    static enum StorageKey {
        SK_ROUTES,
    }

    function initialize() {
        AppBase.initialize();
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {
    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
    }

    // Return the initial view of your application here
    function getInitialView() as [Views] or [Views, InputDelegates] {
        var view = new StartView();
        return [ view, new StartDelegate(view) ];
    }

}

function getApp() as VelotafApp {
    return Application.getApp() as VelotafApp;
}
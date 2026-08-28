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

    (:release)
    function onStart(state as Dictionary?) as Void {
        RouteManager.loadRoutes();
    }

    (:debug)
    function onStart(state as Dictionary?) as Void {
        RouteManager.routes = [
            new RouteManager.Route([0, 4269, 0, RouteManager.BIKE_GRAVEL, 0, 0]),
            new RouteManager.Route([0x0181, 6942, 0, RouteManager.BIKE_ROAD, 0, 0]),
            new RouteManager.Route([0x0F82, 78220, 2660, RouteManager.BIKE_MTB, 0, 0]),
        ];

        RouteManager.loadRoutes();
    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
        SensorHelper.disableHR();
        SensorHelper.disableLocation();
        RouteManager.storeRoutes();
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
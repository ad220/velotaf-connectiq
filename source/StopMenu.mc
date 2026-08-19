import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.ActivityRecording;


class StopDelegate extends WatchUi.Menu2InputDelegate {

    private var session as ActivityRecording.Session;
    private var route as RouteManager.Route;

    public function initialize(session as ActivityRecording.Session, route as RouteManager.Route) {
        Menu2InputDelegate.initialize();

        self.session = session;
        self.route = route;
    }

    public function onSelect(item as MenuItem) as Void {
        var id = item.getId();
        if (id==:resume) {
            session.start();
            switchToView(new ActivityView(route), new ActivityDelegate(session), SLIDE_RIGHT);
            return;
        }

        if (id==:save) {
            session.save();
        } else {
            session.discard();
        }
        var view = new StartView();
        switchToView(view, new StartDelegate(view), SLIDE_LEFT);
    }

    public function onBack() as Void {
        // don't pop menu on back
    }
}
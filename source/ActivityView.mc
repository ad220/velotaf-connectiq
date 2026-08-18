import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.ActivityRecording;
import Toybox.Activity;
import Toybox.Timer;


class ActivityView extends WatchUi.View {

    private var route       as RouteManager.Route;
    private var timer       as Timer.Timer?;

    public function initialize(route as RouteManager.Route) {
        View.initialize();

        self.route      = route;
    }

    public function onLayout(dc as Dc) as Void {
        // var info = Activity.getActivityInfo();

        setLayout([
            // distance label
            new Text({
                :identifier     => :distance,
                :text           => route.distance.toString(),
                :font           => Graphics.FONT_SMALL,
                :justification  => Graphics.TEXT_JUSTIFY_CENTER,
                :locX           => 0.50 * Screen.WIDTH,
                :locY           => 0.10 * Screen.HEIGHT,
            }),

            // time label
            new Text({
                :identifier     => :time,
                :font           => Graphics.FONT_LARGE,
                :justification  => Graphics.TEXT_JUSTIFY_CENTER,
                :locX           => 0.50 * Screen.WIDTH,
                :locY           => 0.30 * Screen.HEIGHT,
            }),

            // personal best
            new Text({
                :text           => RouteManager.formatTimeAccurate(route.personalBest),
                :font           => Graphics.FONT_TINY,
                :justification  => Graphics.TEXT_JUSTIFY_CENTER,
                :locX           => 0.50 * Screen.WIDTH,
                :locY           => 0.70 * Screen.HEIGHT,
            }),

            // weekly best
            new Text({
                :text           => RouteManager.formatTimeAccurate(route.weeklyBest),
                :font           => Graphics.FONT_TINY,
                :justification  => Graphics.TEXT_JUSTIFY_CENTER,
                :locX           => 0.50 * Screen.WIDTH,
                :locY           => 0.80 * Screen.HEIGHT,
            }),
        ]);
    }

    public function onShow() as Void {
        if (timer != null) { timer.stop(); }

        timer = new Timer.Timer();
        timer.start(new Method(WatchUi, :requestUpdate), 1000, true);
    }

    public function onUpdate(dc as Dc) as Void {
        View.onUpdate(dc);

        var info = Activity.getActivityInfo();

        if (route.distance == 0) {
            var distanceLabel = findDrawableById(:distance) as Text;
            var distanceStr = RouteManager.formatDistance((info.elapsedDistance as Float).toNumber());

            distanceLabel.setText(distanceStr);
        }

        (findDrawableById(:time) as Text)
            .setText(RouteManager.formatTime(info.elapsedTime as Number));
    }

    public function onHide() as Void {
        if (timer != null) { timer.stop(); }
        timer = null;
    }
}


class ActivityDelegate extends WatchUi.BehaviorDelegate {

    private var session as ActivityRecording.Session;

    public function initialize(session as ActivityRecording.Session) {
        BehaviorDelegate.initialize();

        self.session = session;
    }

    public function onSelect() as Boolean {
        session.stop();
        // open stop menu
        return true;
    }

    public function onBack() as Boolean {
        // don't pop view on back
        return true;
    }
}
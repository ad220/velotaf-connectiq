import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.ActivityRecording;
import Toybox.Activity;
import Toybox.Timer;
import Toybox.Time;


class ActivityView extends WatchUi.View {

    private var route       as RouteManager.Route;
    private var timer       as Timer.Timer?;

    public function initialize(route as RouteManager.Route) {
        View.initialize();

        self.route      = route;
    }

    public function onLayout(dc as Dc) as Void {
        var fontMedium  = loadResource(Rez.Fonts.Medium) as FontReference;
        var fontMonoS   = loadResource(Rez.Fonts.MonoS) as FontReference;
        // var fontMonoM   = loadResource(Rez.Fonts.MonoM) as FontReference;
        var fontMonoL   = loadResource(Rez.Fonts.MonoL) as FontReference;

        setLayout([
            // distance label
            new Text({
                :identifier     => :distance,
                :text           => route.formatSpecs(),
                :font           => fontMedium,
                :justification  => Graphics.TEXT_JUSTIFY_CENTER,
                :locX           => 0.50 * Screen.WIDTH,
                :locY           => 0.27 * Screen.HEIGHT,
            }),

            // time label
            new Text({
                :identifier     => :time,
                :font           => fontMonoL,
                :justification  => Graphics.TEXT_JUSTIFY_CENTER,
                :locX           => 0.50 * Screen.WIDTH,
                :locY           => 0.38 * Screen.HEIGHT,
            }),

            // daytime label
            new Text({
                :identifier     => :daytime,
                :font           => fontMonoL,
                :justification  => Graphics.TEXT_JUSTIFY_CENTER,
                :locX           => 0.50 * Screen.WIDTH,
                :locY           => 0.78 * Screen.HEIGHT,
            }),

            // personal best
            new Text({
                :text           => RouteManager.formatTimeAccurate(route.personalBest),
                :font           => fontMonoS,
                :justification  => Graphics.TEXT_JUSTIFY_CENTER,
                :locX           => 0.50 * Screen.WIDTH,
                :locY           => 0.58 * Screen.HEIGHT,
            }),

            // weekly best
            new Text({
                :text           => RouteManager.formatTimeAccurate(route.weeklyBest),
                :font           => fontMonoS,
                :justification  => Graphics.TEXT_JUSTIFY_CENTER,
                :locX           => 0.50 * Screen.WIDTH,
                :locY           => 0.66 * Screen.HEIGHT,
            }),
        ]);
    }

    public function onShow() as Void {
        if (timer != null) { timer.stop(); }

        timer = new Timer.Timer();
        timer.start(new Method(WatchUi, :requestUpdate), 1000, true);
    }

    public function onUpdate(dc as Dc) as Void {
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }

        var info = Activity.getActivityInfo() as Activity.Info;
        (findDrawableById(:time) as Text)
            .setText(RouteManager.formatTime(info.timerTime as Number));
        
        var daytime = Time.Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        (findDrawableById(:daytime) as Text)
            .setText(daytime.hour + ":" + daytime.min.format("%02d"));

        if (route.distance == 0) {
            var distance = info.elapsedDistance;

            if (distance != null) {
                distance = RouteManager.formatDistance(distance.toNumber());
                (findDrawableById(:distance) as Text).setText(distance);
            }

        }

        View.onUpdate(dc);

        route.drawIcon(dc, 0.41 * Screen.WIDTH, 0.05 * Screen.HEIGHT);
    }

    public function onHide() as Void {
        if (timer != null) { timer.stop(); }
        timer = null;
    }
}


class ActivityDelegate extends WatchUi.BehaviorDelegate {

    private var session as Session;
    private var route as RouteManager.Route;

    public function initialize(session as Session, route as RouteManager.Route) {
        BehaviorDelegate.initialize();

        self.session = session;
        self.route = route;
    }

    public function onSelect() as Boolean {
        return false;
    }

    public function onKey(keyEvent as KeyEvent) as Boolean {
        if (keyEvent.getKey() == KEY_ENTER and keyEvent.getType() == PRESS_TYPE_ACTION) {
            session.stop();
            switchToView(
                new Rez.Menus.StopMenu(),
                new StopMenuDelegate(session, route),
                SLIDE_LEFT
            );
            return true;
        }
        return false;
    }

    public function onBack() as Boolean {
        // don't pop view on back
        return true;
    }
}
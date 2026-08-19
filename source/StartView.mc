import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.ActivityRecording;


class StartView extends WatchUi.View {

    var selected as Number;

    public function initialize() {
        View.initialize();

        self.selected = 0;
    }

    public function onLayout(dc as Dc) as Void {
        setLayout([
            // logo
            new Bitmap({
                :rezId  => Rez.Drawables.LauncherIcon,
                :locX   => 0.45 * Screen.WIDTH,
                :locY   => 0.20 * Screen.HEIGHT,
            }),
            
            // title
            new Text({
                :text           => Rez.Strings.AppName,
                // :color          => Graphics.COLOR_WHITE,
                // :font           => Graphics.FONT_MEDIUM,
                :justification  => Graphics.TEXT_JUSTIFY_CENTER,
                :locX           => 0.50 * Screen.WIDTH,
                :locY           => 0.35 * Screen.HEIGHT,
            }),

            // vertical carousel
            new Text({
                :text           => "⌃\n\n⌄",
                // :color          => Graphics.COLOR_WHITE,
                // :font           => Graphics.FONT_MEDIUM,
                :justification  => Graphics.TEXT_JUSTIFY_CENTER,
                :locX           => 0.50 * Screen.WIDTH,
                :locY           => 0.60 * Screen.HEIGHT,
            }),
            new Text({
                :justification  => Graphics.TEXT_JUSTIFY_CENTER,
                :identifier     => :routeLabel,
                :locX           => 0.50 * Screen.WIDTH,
                :locY           => 0.65 * Screen.HEIGHT,
            }),
        ]);
    }

    public function onUpdate(dc as Dc) as Void {
        var routeLabel = findDrawableById(:routeLabel) as Text;

        if (selected < RouteManager.routes.size()) {
            routeLabel.setText(RouteManager.routes[selected].toString());
        }
        else {
            routeLabel.setText(Rez.Strings.NewAuto);
        }

        View.onUpdate(dc);
    }
}


class StartDelegate extends WatchUi.BehaviorDelegate {

    private var view as StartView;

    public function initialize(view as StartView) {
        BehaviorDelegate.initialize();

        self.view = view;
    }

    public function onPreviousPage() as Boolean {
        view.selected += view.selected == 0 ? RouteManager.routes.size() : -1;
        requestUpdate();
        return true;
    }

    public function onNextPage() as Boolean {
        view.selected = (view.selected + 1) % (RouteManager.routes.size() + 1);
        requestUpdate();
        return true;
    }

    public function onSelect() as Boolean {
        return false;
    }

    public function onKey(keyEvent as KeyEvent) as Boolean {
        if (keyEvent.getKey() != KEY_ENTER or keyEvent.getType() != PRESS_TYPE_ACTION) {
            return false;
        }

        var route;
        if (view.selected == RouteManager.routes.size()) {
            route = RouteManager.createRouteDraft();
            // TODO: launch edit screen
        } else {
            route = RouteManager.routes[view.selected];
        }

        var session = ActivityRecording.createSession({
            :name       => "Vélotaf",
            :sport      => Activity.SPORT_CYCLING,
            :subSport   => route.bikeType as $.Toybox.Activity.SubSport,
        });
        session.start();

        switchToView(new ActivityView(route), new ActivityDelegate(session, route), SLIDE_LEFT);
        return true;
    }
}
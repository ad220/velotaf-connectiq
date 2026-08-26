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
        var fontSmall   = loadResource(Rez.Fonts.Small) as FontReference;
        var fontMedium  = loadResource(Rez.Fonts.Medium) as FontReference;
        var fontLarge   = loadResource(Rez.Fonts.Large) as FontReference;
        var fontMonoS   = loadResource(Rez.Fonts.MonoS) as FontReference;
        // var fontMonoM   = loadResource(Rez.Fonts.MonoM) as FontReference;
        var fontMonoL   = loadResource(Rez.Fonts.MonoL) as FontReference;

        setLayout([
            // logo
            new Bitmap({
                :rezId  => Rez.Drawables.Icon,
                :locX   => 0.27 * Screen.WIDTH,
                :locY   => 0.10 * Screen.HEIGHT,
            }),
            
            // title
            new Text({
                :text           => Rez.Strings.AppName,
                // :color          => Graphics.COLOR_WHITE,
                :font           => fontMedium,
                :justification  => Graphics.TEXT_JUSTIFY_CENTER,
                :locX           => 0.56 * Screen.WIDTH,
                :locY           => 0.11 * Screen.HEIGHT,
            }),

            // vertical carousel
            new Bitmap({
                :rezId  => Rez.Drawables.Up,
                :locX   => 0.48 * Screen.WIDTH,
                :locY   => 0.30 * Screen.HEIGHT,
            }),
            new Bitmap({
                :rezId  => Rez.Drawables.Down,
                :locX   => 0.48 * Screen.WIDTH,
                :locY   => 0.90 * Screen.HEIGHT,
            }),
            new Text({
                :font           => fontLarge,
                :justification  => Graphics.TEXT_JUSTIFY_CENTER,
                :identifier     => :routeLabel,
                :locX           => 0.50 * Screen.WIDTH,
                :locY           => 0.37 * Screen.HEIGHT,
            }),
            new Text({
                :font           => fontSmall,
                :justification  => Graphics.TEXT_JUSTIFY_CENTER,
                :identifier     => :distanceLabel,
                :locX           => 0.50 * Screen.WIDTH,
                :locY           => 0.50 * Screen.HEIGHT,
            }),
        ]);
    }

    public function onUpdate(dc as Dc) as Void {
        var routeLabel      = findDrawableById(:routeLabel) as Text;
        var distanceLabel   = findDrawableById(:distanceLabel) as Text;
        var routes = RouteManager.routes;


        if (selected < routes.size()) {
            routeLabel.setText(routes[selected].toString());
            distanceLabel.setText(routes[selected].formatSpecs());
        }
        else {
            routeLabel.setText(Rez.Strings.NewAuto);
        }

        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }

        View.onUpdate(dc);

        if (selected < routes.size()) {
            routes[selected].drawIcon(dc, 0.41 * Screen.WIDTH, 0.64 * Screen.HEIGHT);
        }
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

        if (view.selected == RouteManager.routes.size()) {
            var route = RouteManager.createRouteDraft();
            route.distance = -1;
            var dlgt = new FormMenu.FormDelegate(route);
            switchToView(dlgt.getMenu(), dlgt, SLIDE_LEFT);
            return true;
        }

        var route = RouteManager.routes[view.selected];

        var session = ActivityRecording.createSession({
            :name       => "Vélotaf",
            :sport      => Activity.SPORT_CYCLING,
            :subSport   => RouteManager.BIKE_ACTIVITY_TABLE[route.bikeType],
        });
        session.start();

        switchToView(new ActivityView(route), new ActivityDelegate(session, route), SLIDE_LEFT);
        return true;
    }
}
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.ActivityRecording;
import Toybox.Timer;


class StartView extends WatchUi.View {

    var selected as Number;
    var timer as Timer.Timer?;

    public function initialize() {
        View.initialize();

        self.selected = 0;
    }

    public function onLayout(dc as Dc) as Void {
        var fontSmall   = loadResource(Rez.Fonts.Small) as FontReference;
        var fontMedium  = loadResource(Rez.Fonts.Medium) as FontReference;
        var fontLarge   = loadResource(Rez.Fonts.Large) as FontReference;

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

            onHide();
        }
        else {
            routeLabel.setText(Rez.Strings.NewAuto);
            distanceLabel.setText("GPS");
            
            if (timer == null) {
                SensorHelper.enableLocation();
                timer = new Timer.Timer();
                timer.start(new Method(WatchUi, :requestUpdate), 1000, true);
            }
        }

        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }

        View.onUpdate(dc);

        if (selected < routes.size()) {
            routes[selected].drawIcon(dc, 0.41 * Screen.WIDTH, 0.64 * Screen.HEIGHT);
        } else {
            var loc = Position.getInfo();
            dc.drawRoundedRectangle(0.4175 * Screen.WIDTH, 0.64 * Screen.HEIGHT, 0.165 * Screen.WIDTH, 0.05 * Screen.HEIGHT, 0.025 * Screen.WIDTH);
            dc.fillRoundedRectangle(0.4300 * Screen.WIDTH, 0.65 * Screen.HEIGHT, 0.035 * Screen.WIDTH * loc.accuracy, 0.03 * Screen.HEIGHT, 0.02 * Screen.WIDTH);
        }
    }

    public function onHide() as Void {
        if (timer != null) {
            timer.stop();
            timer = null;
            SensorHelper.disableLocation();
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
            var timer = view.timer;
            if (timer != null) {
                timer.stop();
                view.timer = null;
            }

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

        if (route.distance != 0) {
            var distance = session.createField("distance", 0, FitContributor.DATA_TYPE_UINT32,
                {:mesgType => FitContributor.MESG_TYPE_SESSION, :units => "m", :nativeNum => 9});
            distance.setData(route.distance);
        }
        else {
            SensorHelper.enableLocation();
        }

        SensorHelper.enableHR();
        session.start();

        switchToView(new ActivityView(route), new ActivityDelegate(session, route), SLIDE_LEFT);
        return true;
    }

    public function onMenu() as Boolean {
        if (view.selected >= RouteManager.routes.size()) { return false; }

        var menu = new Rez.Menus.StartMenu();
        switchToView(menu, new StartMenuDelegate(menu, RouteManager.routes[view.selected]), SLIDE_LEFT);
        return true;
    }
}
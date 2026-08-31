import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Graphics;


module FormMenu
{

class FormTitle extends WatchUi.Drawable {

    private var title as String;
    private var font as FontResource;

    public function initialize(title as String or ResourceId) {
        Drawable.initialize({});

        self.title = title instanceof String ? title : loadResource(title) as String;
        self.font = loadResource(Rez.Fonts.Large) as FontResource;
    }

    public function draw(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

        dc.drawText(0.5*dc.getWidth(), 0.5*dc.getHeight(), font, title,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    public function setTitle(title as String) as Void {
        self.title = title;
    }
}


class FormItem extends WatchUi.CustomMenuItem {

    private var font as FontResource;

    public function initialize(label as String or ResourceId, id as Number) {
        CustomMenuItem.initialize(id, {});

        setLabel(label);
        self.font = loadResource(Rez.Fonts.Medium) as FontResource;
    }

    public function draw(dc as Dc) as Void {
        var width = dc.getWidth();
        var height = dc.getHeight();

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(0.005 * Screen.WIDTH);
        dc.drawRoundedRectangle(width, 0.1*height, 0.84*width, 0.8*height, 0.1*height);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(0.5*width, 0.46*height, font, getLabel(),
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}


class FormDelegate extends WatchUi.Menu2InputDelegate {

    private enum FormField {
        FORM_DESTINATION,
        FORM_RETURN_CONFIRM,
        FORM_BIKETYPE,
        FORM_DISTANCE_CONFIRM,
        FORM_DISTANCE,
        FORM_ASCENT,
        FORM_DESCENT,

        FORM_END,
    }

    (:initialized) private var menu as CustomMenu;
    private var route as RouteManager.Route;
    private var field as FormField;

    public function initialize(route as RouteManager.Route) {
        Menu2InputDelegate.initialize();

        self.route = route;
        self.field = 0 as FormField;
        initMenu();
    }

    private function initMenu() as Void {
        if (field > FORM_DISTANCE_CONFIRM) {
            var title = [
                Rez.Strings.Distance,
                Rez.Strings.Ascent,
                Rez.Strings.Descent
            ][field - FORM_DISTANCE];

            var view = new NumInputView(loadResource(title) as String);
            pushView(view, new NumInputDelegate(view, method(:onNumInput)), SLIDE_DOWN);
            return;
        }

        var options = {:titleItemHeight => (Screen.HEIGHT / 10) << 1};
        menu = new CustomMenu((Screen.HEIGHT / 12) << 1, 0x000000, options);

        if (field == FORM_DESTINATION) {
            menu.setTitle(new FormTitle(Rez.Strings.Destination));
            for (var i=0; i<RouteManager.ROUTE_RETURN; i++) {
                menu.addItem(new FormItem(RouteManager.ROUTE_LABELS_TABLE[i], i));
            }
            return;
        }
        if (field == FORM_BIKETYPE) {
            menu.setTitle(new FormTitle(Rez.Strings.BikeType));
            for (var i=0; i<RouteManager.BIKE_END as Number; i++) {
                menu.addItem(new FormItem(RouteManager.BIKE_LABELS_TABLE[i], i));
            }
            return;
        }
        if (field == FORM_RETURN_CONFIRM) {
            // use larger title menu
            menu.setTitle(new FormTitle(Rez.Strings.ReturnConfirm));
        }
        if (field == FORM_DISTANCE_CONFIRM) {
            menu.setTitle(new FormTitle(Rez.Strings.DistanceConfirm));
        }
        menu.addItem(new FormItem(Rez.Strings.Yes, 1));
        menu.addItem(new FormItem(Rez.Strings.No, 0));
    }

    public function onNumInput(input as Number) as Void {
        var method = [:setDistance, :setAscent, :setDescent][field - FORM_DISTANCE];
        route.method(method).invoke(input);

        field = (field + 1) as FormField;
        if (field == FORM_END) { onBack(); return; }

        initMenu();
    }

    public function getMenu() as CustomMenu {
        return menu;
    }

    public function onSelect(item as MenuItem) as Void {
        if      (field == FORM_DESTINATION) {
            route.id = item.getId() as Number;
        }
        else if (field == FORM_RETURN_CONFIRM) {
            route.setDestination(route.id | (item.getId() as Number << 7));
        }
        else if (field == FORM_BIKETYPE) {
            route.bikeType = item.getId() as RouteManager.BikeType;

            if      (route.distance == -1) {
                // auto / SAT distance, skip remaining fields
                route.distance = 0;
                onBack();
                return;
            }
            else if (route.distance == 0) {
                // presumably first route setup, skip edit warning
                field = (field + 1) as FormField;
            }
        }
        else if (field == FORM_DISTANCE_CONFIRM) {
            if (item.getId() == 0) {
                onBack();
                return;
            }
        }

        field = (field + 1) as FormField;
        if (field == FORM_END) { onBack(); return; }

        initMenu();
        if (field < FORM_DISTANCE_CONFIRM) { switchToView(menu, self, SLIDE_DOWN); }
    }

    public function onBack() as Void {
        route.stackUp();

        var view = new StartView();
        switchToView(view, new StartDelegate(view), SLIDE_RIGHT);
    }

}


class NumButton extends WatchUi.Selectable {

    private var id as Number;

    (:typecheck(false))
    public function initialize(options as Dictionary) {
        Selectable.initialize(options);

        self.id = options.get(:value) as Number;
    }

    public function draw(dc as Dc) as Void {
        Selectable.draw(dc);

        var label;
        if (id >= 0) {
            label = id.toString();
        } else {
            label = id == -1 ? "<" : ".";
        }
        if (getState() == :stateHighlighted) {
            dc.fillRectangle(locX, locY, width, height);
            dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_WHITE);
            dc.drawText(0.5*width+locX, 0.5*height+locY, Graphics.FONT_SMALL, label, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        } else {
            dc.drawText(0.5*width+locX, 0.5*height+locY, Graphics.FONT_SMALL, label, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }

    public function getId() as Number {
        return id;
    }

}

class NumInputView extends WatchUi.View {

    private var title as String;
    private var input as String;
    (:initialized) private var hilighted as NumButton;
    (:initialized) private var inputLabel as Text;

    public function initialize(title as String) {
        View.initialize();

        self.title = title;
        self.input = "";
    }

    public function onLayout(dc as Dc) as Void {
        var layout = Rez.Layouts.NumInputLayout(dc);
        setLayout(layout);
        setKeyToSelectableInteraction(true);

        inputLabel = findDrawableById("NumLabel") as Text;
        hilighted = findDrawableById("ZeroButton") as NumButton;

        (findDrawableById("NumInputTitle") as Text).setText(title);
        inputLabel.setText(input);
    }


    public function addNumber(n as Number) as Void {
        var inSize = input.length();

        if      (n >= 0) {
            if (inSize < 6) { // max 6 digits
                input += n;
            }
        }
        else if (n == -1) {
            if (inSize == 0) { return; }
            else {
                input = input.substring(0, inSize - 1) as String;
            }
        }

        inputLabel.setText(input);
    }

    public function setHilighted(button as NumButton, onSelect as Boolean) as Void {
        if (hilighted != button) {
            hilighted.setState(:stateDefault);
            mKeyToSelectable = (11 - button.getId()) % 11;
            hilighted = button;
        }
    }

    public function getKey() as String {
        return title;
    }

    public function getInput() as String {
        return input;
    }
}

class NumInputDelegate extends WatchUi.BehaviorDelegate {

    private var view as NumInputView;
    private var callback as Method(Number) as Void;

    public function initialize(view as NumInputView, callback as Method(Number) as Void) {
        BehaviorDelegate.initialize();

        self.view = view;
        self.callback = callback;
    }

    public function onSelectable(selectableEvent as SelectableEvent) as Boolean {
        var button = selectableEvent.getInstance();
        if (button instanceof NumButton) {
            var state = button.getState();
            view.setHilighted(button, state == :stateSelected);
            if (state == :stateSelected) {
                view.addNumber(button.getId());
                button.setState(selectableEvent.getPreviousState());
            }
        }
        return true;
    }

    public function onBack() as Boolean {
        var input = view.getInput().toNumber();
        if (input == null) { return true; }

        popView(SLIDE_IMMEDIATE);
        callback.invoke(input);
        return true;
    }
}

} // module FormMenu

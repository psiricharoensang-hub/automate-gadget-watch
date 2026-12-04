using Toybox.Application.Properties;
using Toybox.Lang;

class ScriptStore {

    private static const DEFAULT_SCRIPTS = "Lights|lights;Coffee maker|coffee;Garage door|garage;Radio|radio";

    public static var names as Array = [];
    public static var ids as Array = [];

    public static function load() as Void {
        var raw = null;
        try {
            var value = Properties.getValue("scripts");
            if (value instanceof Lang.String) {
                raw = value;
            }
        } catch (e) {
            raw = null;
        }
        if (raw == null) {
            raw = DEFAULT_SCRIPTS;
        }
        parse(raw);
    }

    public static function parse(raw as String) as Void {
        var newNames = [];
        var newIds = [];
        var entries = split(raw, ";");
        for (var i = 0; i < entries.size(); i += 1) {
            var entry = entries[i] as String;
            var bar = entry.find("|");
            var name = entry;
            var id = entry;
            if (bar != null) {
                name = trim(entry.substring(0, bar));
                id = trim(entry.substring(bar + 1, entry.length()));
            } else {
                name = trim(entry);
                id = trim(entry);
            }
            if (name.length() > 0) {
                newNames.add(name);
                newIds.add(id);
            }
        }
        if (newNames.size() > 0) {
            names = newNames;
            ids = newIds;
        }
    }

    private static function split(str as String, sep as String) as Array {
        var out = [];
        var rest = str;
        var done = false;
        while (!done) {
            var idx = rest.find(sep);
            if (idx == null) {
                out.add(rest);
                done = true;
            } else {
                out.add(rest.substring(0, idx));
                rest = rest.substring(idx + 1, rest.length());
            }
        }
        return out;
    }

    private static function trim(str as String) as String {
        var s = 0;
        var e = str.length();
        var done = false;
        while (!done) {
            done = true;
            if (s < e) {
                var c = str.substring(s, s + 1);
                if (c.equals(" ") || c.equals("\t")) {
                    s += 1;
                    done = false;
                }
            }
        }
        done = false;
        while (!done) {
            done = true;
            if (e > s) {
                var c = str.substring(e - 1, e);
                if (c.equals(" ") || c.equals("\t")) {
                    e -= 1;
                    done = false;
                }
            }
        }
        return str.substring(s, e);
    }
}

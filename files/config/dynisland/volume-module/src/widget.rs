use dynisland_core::{
    abi::{gdk, glib, gtk},
    cast_dyn_any,
    dynamic_activity::DynamicActivity,
    dynamic_property::PropertyUpdate,
    graphics::{
        activity_widget::boxed_activity_mode::ActivityMode, widgets::scrolling_label::ScrollingLabel,
    },
};
use gtk::prelude::*;
use std::{cell::Cell, process::Command, rc::Rc, time::{Duration, Instant}};

fn run(cmd: &'static str, args: Vec<String>) {
    std::thread::spawn(move || {
        let _ = Command::new(cmd).args(args).status();
    });
}

fn slider(icon: &gtk::Widget) -> (gtk::Box, gtk::Scale) {
    let scale = gtk::Scale::with_range(gtk::Orientation::Horizontal, 0.0, 100.0, 1.0);
    scale.set_hexpand(true);
    scale.set_valign(gtk::Align::Center);
    scale.set_size_request(180, -1);
    let row = gtk::Box::new(gtk::Orientation::Horizontal, 10);
    row.append(icon);
    row.append(&scale);
    (row, scale)
}

fn vol_icon(vol: i32, muted: bool) -> &'static str {
    if muted || vol == 0 { "󰝟" } else if vol < 50 { "󰖀" } else { "󰕾" }
}

pub fn get_activity(
    prop_send: tokio::sync::mpsc::UnboundedSender<PropertyUpdate>,
    module: &str,
    name: &str,
    window: &str,
) -> DynamicActivity {
    let mut act = DynamicActivity::new_with_metadata(
        prop_send,
        module,
        name,
        Some(window),
        vec![("instance".to_string(), "0".to_string())],
    );
    let aw = act.get_activity_widget();
    aw.add_css_class(name);

    // minimal: icon only
    let minimal = ScrollingLabel::new();
    minimal.set_text("󰕾");
    // compact: summary text
    let compact = gtk::Label::new(Some("󰕾 --  󰃟 --"));
    compact.set_size_request(120, 40);
    // expanded: mute button + volume slider, brightness slider
    let mute = gtk::Button::with_label("󰕾");
    mute.add_css_class("vol-mute");
    mute.connect_clicked(|_| {
        run("wpctl", vec!["set-mute".into(), "@DEFAULT_AUDIO_SINK@".into(), "toggle".into()])
    });
    let (vrow, vscale) = slider(mute.upcast_ref());
    let bicon = gtk::Label::new(Some("󰃟"));
    let (brow, bscale) = slider(bicon.upcast_ref());
    let expanded = gtk::Box::new(gtk::Orientation::Vertical, 12);
    expanded.add_css_class("vol-expanded");
    expanded.set_size_request(300, 110);
    expanded.set_valign(gtk::Align::Center);
    expanded.set_halign(gtk::Align::Center);
    expanded.append(&vrow);
    expanded.append(&brow);

    // user-drag guard: don't fight the poller while dragging
    let last_user = Rc::new(Cell::new(Instant::now() - Duration::from_secs(10)));
    let lu = last_user.clone();
    vscale.connect_change_value(move |_, _, v| {
        lu.set(Instant::now());
        run("wpctl", vec!["set-volume".into(), "@DEFAULT_AUDIO_SINK@".into(), format!("{:.2}", v.clamp(0.0, 100.0) / 100.0)]);
        glib::Propagation::Proceed
    });
    let lu = last_user.clone();
    bscale.connect_change_value(move |_, _, v| {
        lu.set(Instant::now());
        run("brightnessctl", vec!["-q".into(), "set".into(), format!("{}%", v.clamp(1.0, 100.0) as i32)]);
        glib::Propagation::Proceed
    });

    let (minimal_w, compact_w, expanded_w) = (minimal.clone(), compact.clone(), expanded.clone());
    act.add_dynamic_property("state", "0 0 0".to_string()).unwrap();
    act.subscribe_to_property("state", move |val| {
        let Some(s) = cast_dyn_any!(val, String) else { return };
        let n: Vec<i32> = s.split_whitespace().filter_map(|x| x.parse().ok()).collect();
        let [vol, muted, bri] = n[..] else { return };
        let icon = vol_icon(vol, muted == 1);
        compact.set_label(&format!("{icon} {vol}%  󰃟 {bri}%"));
        minimal.set_text(icon);
        mute.set_label(icon);
        if last_user.get().elapsed() > Duration::from_millis(1500) {
            vscale.set_value(vol as f64);
            bscale.set_value(bri as f64);
        }
    })
    .unwrap();

    aw.set_minimal_mode_widget(minimal_w);
    aw.set_compact_mode_widget(compact_w);
    aw.set_expanded_mode_widget(expanded_w);
    aw.set_overlay_mode_widget(expanded_ph());

    // left click: compact -> expanded; right click: back one level (sliders handle their own clicks)
    let primary = gtk::GestureClick::new();
    primary.set_button(gdk::BUTTON_PRIMARY);
    primary.connect_released(|g, _, _, _| {
        let aw = g.widget().downcast::<dynisland_core::graphics::activity_widget::ActivityWidget>().unwrap();
        if aw.mode() == ActivityMode::Compact {
            aw.set_mode(ActivityMode::Expanded);
        }
    });
    aw.add_controller(primary);
    let secondary = gtk::GestureClick::new();
    secondary.set_button(gdk::BUTTON_SECONDARY);
    secondary.connect_released(|g, _, _, _| {
        let aw = g.widget().downcast::<dynisland_core::graphics::activity_widget::ActivityWidget>().unwrap();
        match aw.mode() {
            ActivityMode::Compact => aw.set_mode(ActivityMode::Minimal),
            ActivityMode::Expanded => aw.set_mode(ActivityMode::Compact),
            _ => {}
        }
    });
    aw.add_controller(secondary);
    act
}

fn expanded_ph() -> gtk::Box {
    gtk::Box::new(gtk::Orientation::Horizontal, 0)
}

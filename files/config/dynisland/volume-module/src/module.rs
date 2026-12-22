use abi_stable::{
    external_types::crossbeam_channel::RSender,
    sabi_extern_fn,
    sabi_trait::TD_CanDowncast,
    std_types::{
        RBoxError,
        RResult::{self, ROk},
        RString,
    },
};
use dynisland_core::{
    abi::{
        abi_stable, gdk, glib, gtk, log,
        module::{ModuleType, SabiModule, SabiModule_TO, UIServerCommand},
    },
    base_module::{BaseModule, ProducerRuntime},
};
use std::process::Command;

use super::NAME;
use crate::widget;

pub struct VolumeModule {
    base_module: BaseModule<VolumeModule>,
    producers_rt: ProducerRuntime,
}

#[sabi_extern_fn]
pub fn new(app_send: RSender<UIServerCommand>) -> RResult<ModuleType, RBoxError> {
    let this = VolumeModule {
        base_module: BaseModule::new(NAME, app_send),
        producers_rt: ProducerRuntime::new(),
    };
    ROk(SabiModule_TO::from_value(this, TD_CanDowncast))
}

impl SabiModule for VolumeModule {
    fn init(&self) {
        self.base_module.register_producer(producer);
        let provider = gtk::CssProvider::new();
        provider.load_from_string(include_str!("../default.css"));
        glib::MainContext::default().spawn_local(async move {
            gtk::style_context_add_provider_for_display(
                &gdk::Display::default().unwrap(),
                &provider,
                gtk::STYLE_PROVIDER_PRIORITY_APPLICATION,
            );
        });
    }

    fn update_config(&mut self, _config: RString) -> RResult<(), RBoxError> {
        ROk(())
    }

    fn default_config(&self) -> RResult<RString, RBoxError> {
        ROk(RString::from("()"))
    }

    fn restart_producers(&self) {
        self.producers_rt.shutdown_blocking();
        self.producers_rt.reset_blocking();
        for producer in self.base_module.registered_producers().blocking_lock().iter() {
            producer(self)
        }
    }
}

fn out(cmd: &str, args: &[&str]) -> Option<String> {
    let o = Command::new(cmd).args(args).output().ok()?;
    Some(String::from_utf8_lossy(&o.stdout).into_owned())
}

/// "volume% muted(0/1) brightness%"
fn read_state() -> String {
    let v = out("wpctl", &["get-volume", "@DEFAULT_AUDIO_SINK@"]).unwrap_or_default();
    let vol = v
        .split_whitespace()
        .nth(1)
        .and_then(|s| s.parse::<f64>().ok())
        .map_or(0, |f| (f * 100.0).round() as i32);
    let muted = v.contains("[MUTED]") as i32;
    // brightnessctl -m: name,class,cur,percent%,max
    let b = out("brightnessctl", &["-m"]).unwrap_or_default();
    let bri = b
        .split(',')
        .nth(3)
        .and_then(|s| s.trim().trim_end_matches('%').parse::<i32>().ok())
        .unwrap_or(0);
    format!("{vol} {muted} {bri}")
}

fn producer(module: &VolumeModule) {
    let activities = module.base_module.registered_activities();
    if activities.blocking_lock().list_activities().is_empty() {
        let act = widget::get_activity(module.base_module.prop_send(), NAME, "volume-activity", "right");
        module.base_module.register_activity(act).unwrap();
    }
    // bind first: a guard temporary in the `for` expression would live through the loop body (deadlock)
    let list = activities.blocking_lock().list_activities();
    for activity in list {
        let state = activities
            .blocking_lock()
            .get_property_any_blocking(activity.activity(), "state")
            .unwrap();
        module.producers_rt.handle().spawn(async move {
            loop {
                let s = tokio::task::spawn_blocking(read_state).await.unwrap_or_default();
                if let Err(e) = state.lock().await.set(s) {
                    log::warn!("volume state update failed: {e}");
                }
                tokio::time::sleep(tokio::time::Duration::from_millis(500)).await;
            }
        });
    }
}

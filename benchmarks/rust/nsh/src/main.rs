#[path = "../../workload.rs"]
mod workload;

use nsh_core::prelude::*;
use nsh_platform_macos as platform;

#[component]
fn Bench() -> impl IntoElement {
    // The app host is invisible. The first declared window inherits AppOptions.
    view().child(
        nsh_core::element::desktop::window()
            .id("main")
            .content(shot_review),
    )
}

fn shot_review() -> impl IntoElement {
    let frame = signal_with(workload::frame(), SignalEquals::Never);
    // NSH owns this task for the component's lifetime and polls it on the engine thread.
    spawn(async move {
        loop {
            next_frame().await;
            frame.set(workload::frame());
        }
    });

    let header = view().h(px(48.0)).justify_center().child(
        text(move || frame.with(|f| f.header.clone()))
            .text_size(px(20.0))
            .font_weight(FontWeight::BOLD),
    );
    let timeline = view()
        .flex_row()
        .gap(px(2.0))
        .children((0..60).map(|index| {
            view().w(px(13.0)).h(px(18.0)).bg(move || {
                let active = frame.with(|f| f.cursor == index);
                rgb(if active { 0xff7238 } else { 0x394555 })
            })
        }));
    let rows = (0..frame.with_untracked(|f| f.rows.len())).map(|index| {
        view()
            .h(px(28.0))
            .justify_center()
            .bg(move || {
                let selected = frame.with(|f| f.selected == index);
                rgb(if selected { 0x293a4a } else { 0x121b26 })
            })
            .child(
                text(move || frame.with(|f| f.rows[index]))
                    .font_family("Menlo")
                    .text_size(px(15.0)),
            )
    });

    view()
        .flex_1()
        .flex_col()
        .p(px(20.0))
        .bg(rgb(0x121b26))
        .text_color(rgb(0xf2f5fa))
        .child(header)
        .child(timeline)
        .children(rows)
}

fn main() -> std::process::ExitCode {
    workload::start();
    platform::run_app(
        platform::AppSource::Rust(platform::Root::of::<Bench>()),
        platform::AppOptions {
            title: "Aftercourt Bench".into(),
            size: (1000, 720),
            ..Default::default()
        },
    )
}

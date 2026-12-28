#[path = "../../workload.rs"]
mod workload;

use gpui_kit::{
    Bounds, FontWeight, TitlebarOptions, Window, WindowBounds, WindowOptions, application, div,
    prelude::*, px, rgb, size,
};

struct BenchView;

impl Render for BenchView {
    fn render(&mut self, window: &mut Window, _cx: &mut Context<Self>) -> impl IntoElement {
        let workload::Frame {
            header,
            rows,
            selected,
            cursor,
        } = workload::frame();
        window.request_animation_frame();

        div()
            .size_full()
            .flex()
            .flex_col()
            .overflow_hidden()
            .p(px(20.0))
            .bg(rgb(0x121b26))
            .text_color(rgb(0xf2f5fa))
            .child(
                div()
                    .flex()
                    .flex_none()
                    .items_center()
                    .h(px(48.0))
                    .text_size(px(20.0))
                    .font_weight(FontWeight::BOLD)
                    .child(header),
            )
            .child(
                div()
                    .flex()
                    .flex_none()
                    .gap(px(2.0))
                    .h(px(18.0))
                    .children((0..60).map(|index| {
                        let color = if index == cursor { 0xff7238 } else { 0x394555 };
                        div().flex_none().w(px(13.0)).h_full().bg(rgb(color))
                    })),
            )
            .children(rows.into_iter().enumerate().map(|(index, text)| {
                div()
                    .flex()
                    .flex_none()
                    .items_center()
                    .h(px(28.0))
                    .font_family("Menlo")
                    .text_size(px(15.0))
                    .whitespace_nowrap()
                    .when(index == selected, |row| row.bg(rgb(0x293a4a)))
                    .child(text)
            }))
    }
}

fn main() {
    workload::start();
    application().run(|cx| {
        let bounds = Bounds::centered(None, size(px(1000.0), px(720.0)), cx);
        let options = WindowOptions {
            window_bounds: Some(WindowBounds::Windowed(bounds)),
            titlebar: Some(TitlebarOptions {
                title: Some("Aftercourt Bench".into()),
                ..Default::default()
            }),
            ..Default::default()
        };
        if let Err(error) = cx.open_window(options, |_, cx| cx.new(|_| BenchView)) {
            eprintln!("Could not open benchmark window: {error:#}");
            std::process::exit(1);
        }
        cx.activate(true);
    });
}

#[path = "../../workload.rs"]
mod workload;

use std::time::Duration;

use cpui::{App, Color, Options, Ui};

#[derive(Default)]
struct Bench {
    elapsed: Duration,
    frame: Option<workload::Frame>,
}

impl App for Bench {
    fn ui(&mut self, ui: &mut Ui<'_>) {
        // CPUI can repeat layout within one frame. Only sample the workload once.
        let elapsed = ui.elapsed();
        if elapsed != self.elapsed {
            self.elapsed = elapsed;
            self.frame = None;
        }
        let frame = self.frame.get_or_insert_with(workload::frame);
        ui.request_repaint();

        let foreground = Color::hex(0xf2f5fa);
        ui.column()
            .fill()
            .p(20)
            .gap(0)
            .bg(Color::hex(0x121b26))
            .children(|ui| {
                ui.row().w_fill().h(48).items_center().children(|ui| {
                    ui.text(&frame.header)
                        .text_size(20)
                        .font_bold()
                        .text_color(foreground);
                });
                ui.row().h(18).gap(2).children(|ui| {
                    for index in 0..60 {
                        let color = if frame.cursor == index {
                            0xff7238
                        } else {
                            0x394555
                        };
                        ui.row().size(13, 18).bg(Color::hex(color)).children(|_| {});
                    }
                });
                for (index, text) in frame.rows.iter().enumerate() {
                    let row = ui.row().w_fill().h(28).items_center();
                    let row = if frame.selected == index {
                        row.bg(Color::hex(0x293a4a))
                    } else {
                        row
                    };
                    row.children(|ui| {
                        ui.text(text).mono().text_size(15).text_color(foreground);
                    });
                }
            });
    }
}

fn main() -> Result<(), cpui::Error> {
    workload::start();
    let options = Options::new("Aftercourt Bench").size(1000, 720).centered();
    cpui::run(options, Bench::default())
}

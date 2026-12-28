use std::{fs, process, sync::OnceLock, time::Instant};

struct Workload {
    start: Instant,
    labels: Vec<String>,
    steps: Vec<[usize; 3]>,
}

static WORKLOAD: OnceLock<Workload> = OnceLock::new();
static FIRST: OnceLock<Instant> = OnceLock::new();

pub struct Frame {
    pub header: String,
    pub rows: Vec<&'static str>,
    pub selected: usize,
    pub cursor: usize,
}

pub fn start() {
    WORKLOAD.get_or_init(|| {
        let start = Instant::now();
        // The runner generates this private fixture before launching any window.
        let fixture = fs::read_to_string("fixture.txt").unwrap_or_else(|err| {
            eprintln!("Cannot load fixture.txt: {err}");
            process::exit(1);
        });
        let mut lines = fixture.lines();
        let labels = lines.by_ref().take(10_000).map(str::to_owned).collect();
        let steps: Vec<_> = lines.map(parse_step).collect();
        assert_eq!(steps.len(), 600, "Regenerate fixture.txt");
        Workload {
            start,
            labels,
            steps,
        }
    });
}

fn parse_step(line: &str) -> [usize; 3] {
    let mut fields = line.split_whitespace().map(str::parse::<usize>);
    match (fields.next(), fields.next(), fields.next(), fields.next()) {
        (
            Some(Ok(first @ 0..=9980)),
            Some(Ok(selected @ 0..=19)),
            Some(Ok(cursor @ 0..=59)),
            None,
        ) => [first, selected, cursor],
        _ => panic!("Invalid step in generated fixture.txt"),
    }
}

pub fn frame() -> Frame {
    let Some(workload) = WORKLOAD.get() else {
        panic!("Initialize workload before the first frame");
    };
    let now = Instant::now();
    let first = FIRST.get_or_init(|| {
        println!(
            "AC ready {}",
            now.duration_since(workload.start).as_micros()
        );
        now
    });
    let us = now.duration_since(*first).as_micros();
    let index = (us * 60 / 1_000_000) as usize;
    let Some(&[offset, selected, cursor]) = workload.steps.get(index) else {
        println!("AC done {us}");
        process::exit(0);
    };
    println!("AC tick {us} {index}");
    Frame {
        header: format!("Aftercourt    /    Shot review    /    {cursor:02}"),
        rows: workload.labels[offset..offset + 20]
            .iter()
            .map(String::as_str)
            .collect(),
        selected,
        cursor,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn last_valid_viewport() {
        assert_eq!(parse_step("9980 19 59"), [9980, 19, 59]);
    }

    #[test]
    #[should_panic(expected = "Invalid step")]
    fn rejects_viewport_that_would_overrun() {
        parse_step("9981 0 0");
    }

    #[test]
    #[should_panic(expected = "Invalid step")]
    fn rejects_extra_fields() {
        parse_step("0 bad 0 0");
    }
}

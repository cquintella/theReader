use std::env;
use std::error::Error;
use std::fs;
use std::io::{self, Read};
use std::path::{Component, Path};
use thereader_core::Publication;
use thereader_core::markings::{Marking, MarkingStore};

fn hex(text: &str) -> String {
    text.as_bytes()
        .iter()
        .map(|byte| format!("{byte:02x}"))
        .collect()
}

fn main() -> Result<(), Box<dyn Error>> {
    let args: Vec<String> = env::args().skip(1).collect();
    if args.first().is_some_and(|arg| arg == "markings") {
        return markings(&args[1..]);
    }
    if args.as_slice() == ["--help"] {
        println!(
            "TheReader EPUB import and marking helper\n\nUsage:\n  thereader-import INPUT.epub OUTPUT_DIRECTORY\n  thereader-import markings DATABASE list BOOK_HASH\n  thereader-import markings DATABASE save-stdin BOOK_HASH\n  thereader-import markings DATABASE delete BOOK_HASH ID\n\nExtracts declared EPUB resources and prints reading order as tab-separated hexadecimal UTF-8. OUTPUT_DIRECTORY must be a new empty directory.\n\nThe save-stdin command reads seven newline-separated fields: hexadecimal UTF-8 ID and SECTION, decimal START and END, then hexadecimal UTF-8 QUOTE, NOTE and KIND. Marking offsets use UTF-16 code units. KIND is bookmark, highlight or note. The list command emits tab-separated values with text fields encoded as hexadecimal UTF-8. DATABASE is created if needed.\n\nExamples:\n  thereader-import book.epub /tmp/book-resources\n  thereader-import markings /tmp/reader.sqlite list BOOK_SHA256"
        );
        return Ok(());
    }
    if args.len() != 2 {
        return Err("Expected INPUT.epub and OUTPUT_DIRECTORY; use --help".into());
    }
    let book = Publication::open(&args[0])?;
    let root = Path::new(&args[1]);
    if root.read_dir()?.next().is_some() {
        return Err("Output directory must be empty".into());
    }
    for (id, relative) in book.resources() {
        if !relative
            .components()
            .all(|part| matches!(part, Component::Normal(_)))
        {
            return Err(format!("Invalid resource path: {}", relative.display()).into());
        }
        let destination = root.join(relative);
        let Some(parent) = destination.parent() else {
            return Err("Invalid resource path".into());
        };
        fs::create_dir_all(parent)?;
        let (content, _) = book.resource(id)?;
        fs::write(destination, content)?;
    }
    println!(
        "TITLE\t{}",
        hex(book.titles().first().map_or("", String::as_str))
    );
    for index in 0..book.section_count() {
        if book.is_linear(index) != Some(true) {
            continue;
        }
        let Some(path) = book.section_path(index).and_then(Path::to_str) else {
            return Err("Invalid section path".into());
        };
        println!("SECTION\t{}", hex(path));
    }
    fn navigation(points: &[lib_epub::types::NavPoint], depth: usize) {
        for point in points {
            if let Some(path) = point.content.as_ref().and_then(|path| path.to_str()) {
                println!("NAV\t{}\t{}\t{}", depth, hex(&point.label), hex(path));
            }
            navigation(&point.children, depth + 1);
        }
    }
    navigation(book.navigation(), 0);
    Ok(())
}

fn markings(args: &[String]) -> Result<(), Box<dyn Error>> {
    if args.len() < 3 {
        return Err(
            "Usage: thereader-import markings DATABASE list|save-stdin|delete BOOK_HASH [fields]"
                .into(),
        );
    }
    let store = MarkingStore::open(&args[0])?;
    let hash = &args[2];
    match args[1].as_str() {
        "list" if args.len() == 3 => {
            for item in store.list(hash)? {
                println!(
                    "{}\t{}\t{}\t{}\t{}\t{}\t{}",
                    hex(&item.id),
                    hex(&item.section),
                    item.start_utf16,
                    item.end_utf16,
                    hex(&item.quote),
                    hex(&item.note),
                    item.kind
                );
            }
        }
        "save-stdin" if args.len() == 3 => {
            let mut input = String::new();
            io::stdin().lock().take(65_537).read_to_string(&mut input)?;
            if input.len() > 65_536 {
                return Err("Marking input exceeds limit".into());
            }
            let fields: Vec<&str> = input.split('\n').collect();
            if fields.len() != 7 {
                return Err("Invalid marking input".into());
            }
            let decode = |value: &str| -> Result<String, Box<dyn Error>> {
                if !value.len().is_multiple_of(2) {
                    return Err("Invalid hexadecimal input".into());
                }
                let bytes = value
                    .as_bytes()
                    .as_chunks::<2>()
                    .0
                    .iter()
                    .map(|pair| {
                        let value = std::str::from_utf8(pair)?;
                        Ok(u8::from_str_radix(value, 16)?)
                    })
                    .collect::<Result<Vec<u8>, Box<dyn Error>>>()?;
                Ok(String::from_utf8(bytes)?)
            };
            let item = Marking {
                book_hash: hash.clone(),
                id: decode(fields[0])?,
                section: decode(fields[1])?,
                start_utf16: fields[2].parse()?,
                end_utf16: fields[3].parse()?,
                quote: decode(fields[4])?,
                note: decode(fields[5])?,
                kind: decode(fields[6])?,
            };
            store.save(&item)?;
        }
        "delete" if args.len() == 4 => {
            store.delete(hash, &args[3])?;
        }
        _ => return Err("Invalid marking command or arguments".into()),
    }
    Ok(())
}

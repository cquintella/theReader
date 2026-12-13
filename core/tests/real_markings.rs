use thereader_core::Publication;
use thereader_core::markings::{Marking, MarkingStore};

#[test]
#[ignore = "requires THEREADER_TEST_EPUB, THEREADER_TEST_DB and THEREADER_TEST_BOOK_HASH"]
fn saves_reopens_edits_and_deletes_a_real_book_marking() -> Result<(), Box<dyn std::error::Error>> {
    let path = std::env::var_os("THEREADER_TEST_EPUB").ok_or("missing THEREADER_TEST_EPUB")?;
    let database = std::env::var_os("THEREADER_TEST_DB").ok_or("missing THEREADER_TEST_DB")?;
    let book_hash = std::env::var("THEREADER_TEST_BOOK_HASH")
        .map_err(|_| "missing THEREADER_TEST_BOOK_HASH")?;
    let book = Publication::open(path)?;
    let section = book
        .section_path(0)
        .and_then(|p| p.to_str())
        .ok_or("missing section")?;
    let id = book.section_id(0).ok_or("missing resource")?;
    let (data, _) = book.resource(id)?;
    let quote = String::from_utf8(data)?
        .chars()
        .take(20)
        .collect::<String>();
    assert!(!quote.is_empty());
    let marking = Marking {
        id: section.into(),
        book_hash,
        section: section.into(),
        start_utf16: 0,
        end_utf16: quote.encode_utf16().count() as i64,
        quote,
        note: String::new(),
        kind: "highlight".into(),
    };
    let store = MarkingStore::open(&database)?;
    store.save(&marking)?;
    drop(store);
    let store = MarkingStore::open(&database)?;
    assert_eq!(store.list(&marking.book_hash)?, vec![marking.clone()]);
    let mut edited = marking.clone();
    edited.note = edited.quote.clone();
    edited.kind = "note".into();
    store.save(&edited)?;
    assert_eq!(store.list(&marking.book_hash)?, vec![edited]);
    assert!(store.delete(&marking.book_hash, &marking.id)?);
    assert!(store.list(&marking.book_hash)?.is_empty());
    drop(store);
    Ok(())
}

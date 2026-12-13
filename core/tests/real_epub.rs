use thereader_core::Publication;

#[test]
#[ignore = "requires THEREADER_TEST_EPUB pointing to a real EPUB"]
fn opens_real_epub_and_reads_a_section() -> Result<(), Box<dyn std::error::Error>> {
    let path = std::env::var_os("THEREADER_TEST_EPUB")
        .ok_or("THEREADER_TEST_EPUB must point to a real EPUB")?;
    let publication = Publication::open(path)?;
    let index = (0..publication.section_count())
        .find(|&index| publication.is_linear(index) == Some(true))
        .ok_or("publication contains no linear reading section")?;
    let id = publication
        .section_id(index)
        .ok_or("section has no resource ID")?;
    let (content, mime) = publication.resource(id)?;
    assert!(!content.is_empty(), "first linear section is empty");
    assert!(!mime.is_empty(), "first linear section has no media type");
    Ok(())
}

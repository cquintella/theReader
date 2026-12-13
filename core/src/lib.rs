//! EPUB publication access independent of any user interface.

use std::fs::File;
use std::io::BufReader;
use std::path::Path;

use lib_epub::epub::EpubDoc;
use lib_epub::error::EpubError;
use lib_epub::types::NavPoint;

pub mod markings;

/// An open EPUB publication, including its reading order and resources.
pub struct Publication {
    document: EpubDoc<BufReader<File>>,
}

impl Publication {
    /// Opens an EPUB without modifying it.
    pub fn open(path: impl AsRef<Path>) -> Result<Self, EpubError> {
        Ok(Self {
            document: EpubDoc::new(path)?,
        })
    }

    /// Returns the publication's declared titles.
    pub fn titles(&self) -> Vec<String> {
        self.document.get_title()
    }

    /// Returns the number of items in the publication's reading order.
    pub fn section_count(&self) -> usize {
        self.document.spine.len()
    }

    /// Returns whether an item belongs to the linear reading order.
    pub fn is_linear(&self, index: usize) -> Option<bool> {
        self.document.spine.get(index).map(|item| item.linear)
    }

    /// Returns the manifest path for an item in the reading order.
    pub fn section_path(&self, index: usize) -> Option<&Path> {
        let section = self.document.spine.get(index)?;
        self.document
            .manifest
            .get(&section.idref)
            .map(|item| item.path.as_path())
    }

    /// Returns the content and MIME type for a declared resource.
    pub fn resource(&self, id: &str) -> Result<(Vec<u8>, String), EpubError> {
        self.document.get_manifest_item(id)
    }

    /// Returns the resource identifier for an item in reading order.
    pub fn section_id(&self, index: usize) -> Option<&str> {
        self.document
            .spine
            .get(index)
            .map(|item| item.idref.as_str())
    }

    /// Returns the hierarchical navigation points declared by the publication.
    pub fn navigation(&self) -> &[NavPoint] {
        &self.document.catalog
    }

    /// Returns identifiers and paths of the publication's resources.
    pub fn resources(&self) -> impl Iterator<Item = (&str, &Path)> {
        self.document
            .manifest
            .values()
            .map(|item| (item.id.as_str(), item.path.as_path()))
    }
}

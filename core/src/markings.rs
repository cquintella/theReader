//! Persistent annotations associated with an exact book edition.

use std::path::Path;
use std::time::Duration;

use rusqlite::{Connection, Result, params};

/// A selected text interval in one reading section.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Marking {
    pub id: String,
    pub book_hash: String,
    pub section: String,
    pub start_utf16: i64,
    pub end_utf16: i64,
    pub quote: String,
    pub note: String,
    pub kind: String,
}

/// An SQLite database containing markings.
pub struct MarkingStore {
    connection: Connection,
}

impl MarkingStore {
    /// Opens or creates the database and initializes its schema.
    pub fn open(path: impl AsRef<Path>) -> Result<Self> {
        let mut connection = Connection::open(path)?;
        connection.busy_timeout(Duration::from_secs(5))?;
        let version: i64 = connection.pragma_query_value(None, "user_version", |row| row.get(0))?;
        if version > 1 {
            return Err(rusqlite::Error::InvalidQuery);
        }
        if version == 0 {
            let transaction = connection.transaction()?;
            transaction.execute_batch(
                "CREATE TABLE markings (
                    id TEXT PRIMARY KEY NOT NULL,
                    book_hash TEXT NOT NULL,
                    section TEXT NOT NULL,
                    start_utf16 INTEGER NOT NULL CHECK(start_utf16 >= 0),
                    end_utf16 INTEGER NOT NULL CHECK(end_utf16 > start_utf16),
                    quote TEXT NOT NULL,
                    note TEXT NOT NULL,
                    kind TEXT NOT NULL CHECK(kind IN ('bookmark', 'highlight', 'note'))
                );
                CREATE INDEX markings_book_section ON markings(book_hash, section, start_utf16);
                PRAGMA user_version = 1;",
            )?;
            transaction.commit()?;
        }
        Ok(Self { connection })
    }

    /// Creates or updates one marking atomically.
    pub fn save(&self, marking: &Marking) -> Result<()> {
        self.connection.execute(
            "INSERT INTO markings (id, book_hash, section, start_utf16, end_utf16, quote, note, kind)
             VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8)
             ON CONFLICT(id) DO UPDATE SET
               book_hash=excluded.book_hash, section=excluded.section,
               start_utf16=excluded.start_utf16, end_utf16=excluded.end_utf16,
               quote=excluded.quote, note=excluded.note, kind=excluded.kind",
            params![marking.id, marking.book_hash, marking.section, marking.start_utf16,
                    marking.end_utf16, marking.quote, marking.note, marking.kind],
        )?;
        Ok(())
    }

    /// Lists an edition's markings, ordered by section and text position.
    pub fn list(&self, book_hash: &str) -> Result<Vec<Marking>> {
        let mut statement = self.connection.prepare(
            "SELECT id, book_hash, section, start_utf16, end_utf16, quote, note, kind
             FROM markings WHERE book_hash = ?1 ORDER BY section, start_utf16, id",
        )?;
        statement
            .query_map([book_hash], |row| {
                Ok(Marking {
                    id: row.get(0)?,
                    book_hash: row.get(1)?,
                    section: row.get(2)?,
                    start_utf16: row.get(3)?,
                    end_utf16: row.get(4)?,
                    quote: row.get(5)?,
                    note: row.get(6)?,
                    kind: row.get(7)?,
                })
            })?
            .collect()
    }

    /// Removes a marking belonging to an edition.
    pub fn delete(&self, book_hash: &str, id: &str) -> Result<bool> {
        Ok(self.connection.execute(
            "DELETE FROM markings WHERE book_hash = ?1 AND id = ?2",
            params![book_hash, id],
        )? != 0)
    }
}

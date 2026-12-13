# TheReader compatibility patch

This directory contains `lib-epub` 0.3.3 from crates.io under its MIT license. TheReader accepts legacy EPUB 2-style `meta` elements with `name` and `content` attributes in EPUB 3 package metadata. The upstream parser otherwise requires `property` and rejects books that retain this legacy metadata.

The original license is in `LICENSE`. Reevaluate this patch when updating the dependency.

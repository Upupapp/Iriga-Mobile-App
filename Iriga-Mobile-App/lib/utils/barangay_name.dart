/// A barangay's name as headers show it: without the "(Pob.)" that marks
/// the Poblacion barangays (owner, 2026-12-02), so "San Roque (Pob.)" reads
/// "San Roque". Any other suffix a server sends stays: it may be all that
/// tells two barangays of the same name apart.
///
/// Display only. Pickers, filters and anything sent to the server keep the
/// official name, which is what they match on.
String barangayDisplayName(String name) => name.replaceAll(RegExp(r'\s*\(Pob\.\)\s*$'), '').trim();

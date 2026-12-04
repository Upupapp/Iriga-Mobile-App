/// The demo resident and the city facts every demo handler shares.
///
/// SYNTHETIC. "Juan Dela Cruz" is the Philippines' stock placeholder name
/// (the local "John Doe"); every id, address and number here is invented.
/// Never replace it with a real resident's record.
class DemoIdentity {
  DemoIdentity._();

  /// What the Sign In screen's demo button signs in with.
  static const loginIdentifier = 'demo@iriga.demo';
  static const loginPassword = 'iriga-demo';
  static const token = 'iriga-demo-token';

  static const accountNo = 'IRG-RES-2026-900001';
  static const firstName = 'Juan';
  static const middleName = 'Santos';
  static const lastName = 'Dela Cruz';
  static const fullName = 'Juan Santos Dela Cruz';
  static const email = 'juan.delacruz@example.com';
  static const mobile = '0917 000 0001';
  /// Born in 1990, on today's date (owner, 2026-12-02): whenever the app is
  /// shown it is his birthday, so the birthday pop-up and greeting appear.
  /// (On a 29 February, 1988, the nearest leap year.)
  static String get birthdate {
    final now = DateTime.now();
    final year = now.month == 2 && now.day == 29 ? 1988 : 1990;
    String two(int v) => v.toString().padLeft(2, '0');
    return '$year-${two(now.month)}-${two(now.day)}';
  }

  /// His approved profile photo (profile, Digital ID, avatars). AI-generated:
  /// a synthetic face, not a real person (assets/images/demo/README.md).
  static const photoUrl = 'asset:assets/images/demo/resident.jpg';

  /// The birthday greeting's first name line.
  static const birthdayTitle = 'Happy birthday, $firstName!';
  static const sex = 'Male';
  static const civilStatus = 'Married';
  static const occupation = 'Farmer';
  /// As the barangay list names it (official name), so pickers and the
  /// "my barangay only" filters match. Prose says "Barangay San Roque".
  static const barangay = 'San Roque (Pob.)';
  static const purok = 'Purok 3';
  static const address = 'Purok 3, Barangay San Roque, Iriga City, Camarines Sur';

  /// The resident's household (family and shelter screens, and the requests
  /// filed for them): wife Maria, son Jose (Grade 9), daughter Angela.
  static const spouseFirstName = 'Maria';
  static const spouseLastName = 'Dela Cruz';
  static const spouseBirthdate = '1990-11-21';
  static const childFirstName = 'Jose';
  static const childBirthdate = '2011-07-23';
  static const secondChildFirstName = 'Angela';
  static const secondChildBirthdate = '2018-08-14';

  /// The month the account was opened and verified, in days from today: the
  /// resident has used the app for about eleven months.
  static const joinedDaysAgo = 335;

  /// Where an issued document's QR code points, and the host its paper
  /// prints. A reserved .invalid name (RFC 2606) until the City confirms its own
  /// verification host: it can never resolve, so a scan of a demo paper never
  /// leads to a stranger's site; in the app the check is answered by GET /verify.
  static const verifyBase = 'https://iriga.example.invalid/verify';

  static const city = 'City of Iriga';
  static const province = 'Camarines Sur';
  static const cityHall = 'Iriga City Hall, Iriga City, Camarines Sur';

  /// The City of Iriga's 36 barangays, with the official names and suffixes
  /// of the PSA's PSGC (city code 051716, read 2026-12-04): (Pob.) for the
  /// two Poblacion barangays, San Francisco and San Roque.
  static const barangays = [
    'Antipolo', 'Cristo Rey', 'Del Rosario', 'Francia', 'La Anunciacion', 'La Medalla', 'La Purisima',
    'La Trinidad', 'Niño Jesus', 'Perpetual Help', 'Sagrada', 'Salvacion', 'San Agustin', 'San Andres',
    'San Antonio', 'San Francisco (Pob.)', 'San Isidro', 'San Jose', 'San Juan', 'San Miguel', 'San Nicolas',
    'San Pedro', 'San Rafael', 'San Ramon', 'San Roque (Pob.)', 'San Vicente Norte', 'San Vicente Sur',
    'Santa Cruz Norte', 'Santa Cruz Sur', 'Santa Elena', 'Santa Isabel', 'Santa Maria', 'Santa Teresita',
    'Santiago', 'Santo Domingo', 'Santo Niño',
  ];
}

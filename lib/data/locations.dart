/// Titik acuan kelurahan dari respons prakiraan BMKG (adm4).
class District {
  final String name, village, code;
  final double latitude, longitude;
  const District(
    this.name,
    this.village,
    this.code,
    this.latitude,
    this.longitude,
  );
}

const allLocations = [
  District('Coblong', 'Cipaganti', '32.73.02.1001', -6.890432, 107.604010),
  District('Sukajadi', 'Pasteur', '32.73.07.1001', -6.890893, 107.599479),
  District(
    'Antapani',
    'Antapani Kulon',
    '32.73.20.1001',
    -6.909982,
    107.656278,
  ),
  District('Lengkong', 'Cijagra', '32.73.13.1001', -6.944189, 107.625348),
  District('Sukasari', 'Sukarasa', '32.73.01.1001', -6.874227, 107.585396),
  District(
    'Babakan Ciparay',
    'Babakan Ciparay',
    '32.73.03.1001',
    -6.941647,
    107.579840,
  ),
  District('Bojongloa Kaler', 'Kopo', '32.73.04.1001', -6.941315, 107.587422),
  District('Andir', 'Maleber', '32.73.05.1001', -6.909335, 107.572425),
  District(
    'Cicendo',
    'Husein Sastranegara',
    '32.73.06.1001',
    -6.901998,
    107.579405,
  ),
  District('Cidadap', 'Hegarmanah', '32.73.08.1001', -6.874725, 107.600869),
  District('Bandung Wetan', 'Cihapit', '32.73.09.1001', -6.908270, 107.626971),
  District('Astana Anyar', 'Karasak', '32.73.10.1001', -6.948892, 107.607722),
  District('Regol', 'Cigereleng', '32.73.11.1001', -6.940804, 107.610701),
  District('Batununggal', 'Gumuruh', '32.73.12.1001', -6.938085, 107.637143),
  District(
    'Cibeunying Kidul',
    'Padasuka',
    '32.73.14.1001',
    -6.903749,
    107.647612,
  ),
  District('Bandung Kulon', 'Cijerah', '32.73.15.1001', -6.918886, 107.567199),
  District('Kiaracondong', 'Sukapura', '32.73.16.1001', -6.934829, 107.651403),
  District(
    'Bojongloa Kidul',
    'Situsaeur',
    '32.73.17.1001',
    -6.940194,
    107.595362,
  ),
  District(
    'Cibeunying Kaler',
    'Cihaur Geulis',
    '32.73.18.1001',
    -6.901356,
    107.628633,
  ),
  District('Sumur Bandung', 'Braga', '32.73.19.1001', -6.918120, 107.608536),
  District(
    'Bandung Kidul',
    'Batununggal',
    '32.73.21.1001',
    -6.952572,
    107.632006,
  ),
  District('Buahbatu', 'Sekejati', '32.73.22.1001', -6.946022, 107.655080),
  District('Rancasari', 'Cipamokolan', '32.73.23.1001', -6.946769, 107.675904),
  District('Arcamanik', 'Sukamiskin', '32.73.24.1001', -6.913070, 107.673542),
  District('Cibiru', 'Palasari', '32.73.25.1001', -6.913226, 107.724013),
  District(
    'Ujungberung',
    'Pasir Endah',
    '32.73.26.1003',
    -6.904330,
    107.690070,
  ),
  District('Gedebage', 'Cimincrang', '32.73.27.1001', -6.945739, 107.704916),
  District(
    'Panyileukan',
    'Cipadung Kulon',
    '32.73.28.1001',
    -6.921741,
    107.704531,
  ),
  District(
    'Cinambo',
    'Cisaranten Wetan',
    '32.73.29.1001',
    -6.923971,
    107.687560,
  ),
  District('Mandalajati', 'Jatihandap', '32.73.30.1001', -6.895577, 107.663430),
];
final districts = {for (final place in allLocations) place.name: place};
final city = districts['Sumur Bandung']!;

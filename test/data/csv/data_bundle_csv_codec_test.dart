import 'package:flutter_test/flutter_test.dart';
import 'package:odolog/core/failures.dart';
import 'package:odolog/core/typedefs.dart';
import 'package:odolog/data/csv/data_bundle_csv_codec.dart';
import 'package:odolog/domain/backup/data_bundle.dart';
import 'package:odolog/domain/entities/expense.dart';
import 'package:odolog/domain/entities/refuel_entry.dart';
import 'package:odolog/domain/entities/service_log_entry.dart';
import 'package:odolog/domain/entities/vehicle.dart';

ValidationFailure failureOf(Result<DataBundle> result) {
  return result.getLeft().toNullable()! as ValidationFailure;
}

/// A version 3 file, the last one the app wrote, with the given data rows
/// under each section header.
String v3File({
  List<String> vehicles = const [],
  List<String> refuels = const [],
  List<String> serviceLog = const [],
  List<String> expenses = const [],
}) => [
  '"odolog","3"',
  '"vehicles"',
  '"id","name","type","fuelCategory","registrationNo","tankCapacity",'
      '"claimedMileage","insuranceExpiry","pucExpiry","rcExpiry",'
      '"fitnessExpiry","engineOilIntervalKm","generalServiceIntervalDays"',
  ...vehicles,
  '"refuels"',
  '"id","vehicleId","filledAt","odometer","quantity","pricePaid",'
      '"fullTank","variantId","variantOther","stationName","notes",'
      '"odometerOverride"',
  ...refuels,
  '"service_log"',
  '"id","vehicleId","template","performedAt","odometer","cost","note"',
  ...serviceLog,
  '"expenses"',
  '"id","vehicleId","amount","date","odometer","category"',
  ...expenses,
  '',
].join('\n');

DataBundle readOk(String csv) =>
    DataBundleCsvReader.read(csv).getRight().toNullable()!;

void main() {
  group('a version 3 file', () {
    test('vehicles and refuels read back with commas inside fields', () {
      final read = readOk(
        v3File(
          vehicles: [
            '"1","Activa","scooter","petrol","MH12AB1234","5.3","","","","",'
                '"","",""',
            '"2","Swift, hatchback","car","diesel","","","","","","","","",""',
          ],
          refuels: [
            '"1","1","2026-01-15T09:30:00.000","12500.0","4.2","420.0","true",'
                '"iocl-xp100","","Highway Fuels, near the mall",'
                '"Topped up before a trip, in a hurry","false"',
            '"2","2","2026-02-01T18:00:00.000","20000.0","30.0","3000.0",'
                '"false","","","","","true"',
          ],
        ),
      );

      expect(read.vehicles, const [
        Vehicle(
          id: 1,
          name: 'Activa',
          type: VehicleType.scooter,
          fuelCategory: FuelCategory.petrol,
          registrationNo: 'MH12AB1234',
          tankCapacity: 5.3,
        ),
        Vehicle(
          id: 2,
          name: 'Swift, hatchback',
          type: VehicleType.car,
          fuelCategory: FuelCategory.diesel,
        ),
      ]);
      expect(read.entries, [
        RefuelEntry(
          id: 1,
          vehicleId: 1,
          filledAt: DateTime(2026, 1, 15, 9, 30),
          odometer: 12500,
          quantity: 4.2,
          pricePaid: 420,
          fullTank: true,
          variantId: 'iocl-xp100',
          stationName: 'Highway Fuels, near the mall',
          notes: 'Topped up before a trip, in a hurry',
        ),
        RefuelEntry(
          id: 2,
          vehicleId: 2,
          filledAt: DateTime(2026, 2, 1, 18, 0),
          odometer: 20000,
          quantity: 30,
          pricePaid: 3000,
          fullTank: false,
          odometerOverride: true,
        ),
      ]);
    });

    test('a quote mark inside a value is read back, not rejected', () {
      final read = readOk(
        v3File(
          vehicles: [
            '"1","Dad\'s ""old"" scooter","scooter","petrol","","","","","",'
                '"","","",""',
          ],
        ),
      );
      expect(read.vehicles.single.name, 'Dad\'s "old" scooter');
    });

    test('empty optional fields read back as null', () {
      final read = readOk(
        v3File(
          vehicles: ['"1","Bare","other","petrol","","","","","","","","",""'],
          refuels: [
            '"1","1","2026-01-01T00:00:00.000","100.0","2.0","200.0","true",'
                '"","","","","false"',
          ],
        ),
      );

      expect(read.vehicles.single.registrationNo, isNull);
      expect(read.vehicles.single.tankCapacity, isNull);
      expect(read.vehicles.single.engineOilIntervalKm, isNull);
      expect(read.vehicles.single.generalServiceIntervalDays, isNull);
      expect(read.entries.single.variantId, isNull);
      expect(read.entries.single.stationName, isNull);
      expect(read.entries.single.notes, isNull);
    });

    test('an empty id column is read back as an unsaved row', () {
      final read = readOk(
        v3File(
          vehicles: ['"","New","car","petrol","","","","","","","","",""'],
        ),
      );
      expect(read.vehicles.single.id, 0);
    });

    test('the claimed mileage and document dates read back', () {
      final read = readOk(
        v3File(
          vehicles: [
            '"1","Swift","car","petrol","","","21.5",'
                '"2026-08-15T00:00:00.000","2026-04-01T00:00:00.000","",'
                '"2030-01-20T00:00:00.000","",""',
            '"2","Activa","scooter","petrol","","","","","","","","",""',
          ],
        ),
      );

      expect(read.vehicles, [
        Vehicle(
          id: 1,
          name: 'Swift',
          type: VehicleType.car,
          fuelCategory: FuelCategory.petrol,
          claimedMileage: 21.5,
          insuranceExpiry: DateTime(2026, 8, 15),
          pucExpiry: DateTime(2026, 4, 1),
          fitnessExpiry: DateTime(2030, 1, 20),
        ),
        // A vehicle that leaves every newer field empty reads them as null
        // rather than picking up a stray value.
        const Vehicle(
          id: 2,
          name: 'Activa',
          type: VehicleType.scooter,
          fuelCategory: FuelCategory.petrol,
        ),
      ]);
    });

    test('service intervals, service log, and expenses read back', () {
      final read = readOk(
        v3File(
          vehicles: [
            '"1","Activa","scooter","petrol","","","","","","","","2500.0",'
                '"120"',
          ],
          serviceLog: [
            '"1","1","engineOil","2026-01-10T00:00:00.000","12000.0","450.0",'
                '"Full synthetic"',
            '"2","1","generalService","2026-02-01T00:00:00.000","12300.0",'
                '"",""',
          ],
          expenses: [
            '"1","1","800.0","2026-01-20T00:00:00.000","12100.0","Tyre"',
            '"2","1","5000.0","2026-03-01T00:00:00.000","","Insurance"',
          ],
        ),
      );

      expect(read.vehicles.single.engineOilIntervalKm, 2500);
      expect(read.vehicles.single.generalServiceIntervalDays, 120);
      expect(read.serviceLog, [
        ServiceLogEntry(
          id: 1,
          vehicleId: 1,
          template: ServiceTemplate.engineOil,
          performedAt: DateTime(2026, 1, 10),
          odometer: 12000,
          cost: 450,
          note: 'Full synthetic',
        ),
        // An empty cost and note read back as null.
        ServiceLogEntry(
          id: 2,
          vehicleId: 1,
          template: ServiceTemplate.generalService,
          performedAt: DateTime(2026, 2, 1),
          odometer: 12300,
        ),
      ]);
      expect(read.expenses, [
        Expense(
          id: 1,
          vehicleId: 1,
          amount: 800,
          date: DateTime(2026, 1, 20),
          odometer: 12100,
          category: 'Tyre',
        ),
        Expense(
          id: 2,
          vehicleId: 1,
          amount: 5000,
          date: DateTime(2026, 3, 1),
          category: 'Insurance',
        ),
      ]);
    });
  });

  group('older versions', () {
    test('a version 1 file still imports with the new fields null', () {
      // A file written before v2: the six original vehicle columns only.
      final read = DataBundleCsvReader.read(
        '"odolog","1"\n"vehicles"\n'
        '"id","name","type","fuelCategory","registrationNo","tankCapacity"\n'
        '"1","Activa","scooter","petrol","MH12AB1234","5.3"\n'
        '"refuels"\n'
        '"id","vehicleId","filledAt","odometer","quantity","pricePaid",'
        '"fullTank","variantId","variantOther","stationName","notes",'
        '"odometerOverride"\n',
      ).getRight().toNullable()!;

      final vehicle = read.vehicles.single;
      expect(vehicle.name, 'Activa');
      expect(vehicle.registrationNo, 'MH12AB1234');
      expect(vehicle.tankCapacity, 5.3);
      expect(vehicle.claimedMileage, isNull);
      expect(vehicle.insuranceExpiry, isNull);
      expect(vehicle.pucExpiry, isNull);
      expect(vehicle.rcExpiry, isNull);
      expect(vehicle.fitnessExpiry, isNull);
      expect(vehicle.engineOilIntervalKm, isNull);
      expect(vehicle.generalServiceIntervalDays, isNull);
      expect(read.serviceLog, isEmpty);
      expect(read.expenses, isEmpty);
    });

    test('a version 2 file still imports with no service or expense rows', () {
      final read = DataBundleCsvReader.read(
        '"odolog","2"\n"vehicles"\n'
        '"id","name","type","fuelCategory","registrationNo","tankCapacity",'
        '"claimedMileage","insuranceExpiry","pucExpiry","rcExpiry",'
        '"fitnessExpiry"\n'
        '"1","Activa","scooter","petrol","","","","","","",""\n'
        '"refuels"\n'
        '"id","vehicleId","filledAt","odometer","quantity","pricePaid",'
        '"fullTank","variantId","variantOther","stationName","notes",'
        '"odometerOverride"\n',
      ).getRight().toNullable()!;

      expect(read.vehicles.single.name, 'Activa');
      expect(read.vehicles.single.engineOilIntervalKm, isNull);
      expect(read.serviceLog, isEmpty);
      expect(read.expenses, isEmpty);
    });
  });

  group('malformed input', () {
    test('an empty file is rejected', () {
      final result = DataBundleCsvReader.read('');
      expect(failureOf(result).reason, contains('Line 1'));
    });

    test('a missing schema header is rejected', () {
      final result = DataBundleCsvReader.read('"not odolog","1"\n');
      expect(failureOf(result).field, 'schema');
      expect(failureOf(result).reason, contains('Line 1'));
    });

    test('an unsupported schema version is rejected', () {
      final result = DataBundleCsvReader.read(
        '"odolog","4"\n"vehicles"\n'
        '"id","name","type","fuelCategory","registrationNo","tankCapacity"\n'
        '"refuels"\n'
        '"id","vehicleId","filledAt","odometer","quantity","pricePaid",'
        '"fullTank","variantId","variantOther","stationName","notes",'
        '"odometerOverride"\n',
      );
      expect(failureOf(result).reason, contains('version'));
      expect(failureOf(result).reason, contains('Line 1'));
    });

    test('a version 2 file with a stray single-field row after refuels is '
        'rejected, not silently truncated', () {
      final result = DataBundleCsvReader.read(
        '"odolog","2"\n"vehicles"\n'
        '"id","name","type","fuelCategory","registrationNo","tankCapacity",'
        '"claimedMileage","insuranceExpiry","pucExpiry","rcExpiry",'
        '"fitnessExpiry"\n'
        '"refuels"\n'
        '"id","vehicleId","filledAt","odometer","quantity","pricePaid",'
        '"fullTank","variantId","variantOther","stationName","notes",'
        '"odometerOverride"\n'
        '"garbage"\n',
      );
      // A single-field row is not a legitimate section marker in a version
      // 2 file (it has no sections after refuels), so it must reach the row
      // parser and fail loudly on its field count rather than being read as
      // a boundary and dropped.
      expect(failureOf(result).field, 'refuels');
      expect(failureOf(result).reason, contains('Line 6'));
      expect(failureOf(result).reason, contains('expected 12 fields, found 1'));
    });

    test('a missing vehicles section marker is rejected', () {
      final result = DataBundleCsvReader.read('"odolog","1"\n"not vehicles"\n');
      expect(failureOf(result).field, 'vehicles');
      expect(failureOf(result).reason, contains('Line 2'));
    });

    test('unexpected vehicle columns are rejected', () {
      final result = DataBundleCsvReader.read(
        '"odolog","1"\n"vehicles"\n"id","name"\n',
      );
      expect(failureOf(result).field, 'vehicles');
      expect(failureOf(result).reason, contains('Line 3'));
    });

    test('a vehicle row with the wrong number of fields cites its line', () {
      final result = DataBundleCsvReader.read(
        '"odolog","1"\n"vehicles"\n'
        '"id","name","type","fuelCategory","registrationNo","tankCapacity"\n'
        '"1","Activa","scooter"\n'
        '"refuels"\n'
        '"id","vehicleId","filledAt","odometer","quantity","pricePaid",'
        '"fullTank","variantId","variantOther","stationName","notes",'
        '"odometerOverride"\n',
      );
      expect(failureOf(result).field, 'vehicles');
      expect(failureOf(result).reason, contains('Line 4'));
      expect(failureOf(result).reason, contains('expected 6 fields, found 3'));
    });

    test('an unknown fuel category cites its line', () {
      final result = DataBundleCsvReader.read(
        '"odolog","1"\n"vehicles"\n'
        '"id","name","type","fuelCategory","registrationNo","tankCapacity"\n'
        '"1","Activa","scooter","hydrogen","",""\n'
        '"refuels"\n'
        '"id","vehicleId","filledAt","odometer","quantity","pricePaid",'
        '"fullTank","variantId","variantOther","stationName","notes",'
        '"odometerOverride"\n',
      );
      expect(failureOf(result).reason, contains('Line 4'));
      expect(failureOf(result).reason, contains('hydrogen'));
    });

    test('a non numeric odometer in a refuel row cites its line', () {
      final result = DataBundleCsvReader.read(
        '"odolog","1"\n"vehicles"\n'
        '"id","name","type","fuelCategory","registrationNo","tankCapacity"\n'
        '"refuels"\n'
        '"id","vehicleId","filledAt","odometer","quantity","pricePaid",'
        '"fullTank","variantId","variantOther","stationName","notes",'
        '"odometerOverride"\n'
        '"1","1","2026-01-01T00:00:00.000","not a number","2","200","true",'
        '"","","","","false"\n',
      );
      expect(failureOf(result).field, 'refuels');
      expect(failureOf(result).reason, contains('Line 6'));
      expect(failureOf(result).reason, contains('odometer'));
    });

    test('an invalid boolean in a refuel row cites its line', () {
      final result = DataBundleCsvReader.read(
        '"odolog","1"\n"vehicles"\n'
        '"id","name","type","fuelCategory","registrationNo","tankCapacity"\n'
        '"refuels"\n'
        '"id","vehicleId","filledAt","odometer","quantity","pricePaid",'
        '"fullTank","variantId","variantOther","stationName","notes",'
        '"odometerOverride"\n'
        '"1","1","2026-01-01T00:00:00.000","100","2","200","yes",'
        '"","","","","false"\n',
      );
      expect(failureOf(result).reason, contains('Line 6'));
      expect(failureOf(result).reason, contains('fullTank'));
    });

    test('a missing refuels section at end of file is rejected', () {
      final result = DataBundleCsvReader.read(
        '"odolog","1"\n"vehicles"\n'
        '"id","name","type","fuelCategory","registrationNo","tankCapacity"\n',
      );
      expect(failureOf(result).field, 'refuels');
    });

    test('a version 3 file missing the service log section is rejected', () {
      final result = DataBundleCsvReader.read(
        '"odolog","3"\n"vehicles"\n'
        '"id","name","type","fuelCategory","registrationNo","tankCapacity",'
        '"claimedMileage","insuranceExpiry","pucExpiry","rcExpiry",'
        '"fitnessExpiry","engineOilIntervalKm","generalServiceIntervalDays"\n'
        '"refuels"\n'
        '"id","vehicleId","filledAt","odometer","quantity","pricePaid",'
        '"fullTank","variantId","variantOther","stationName","notes",'
        '"odometerOverride"\n',
      );
      expect(failureOf(result).field, 'service_log');
    });

    test(
      'a service log row with the wrong number of fields cites its line',
      () {
        final result = DataBundleCsvReader.read(
          '"odolog","3"\n"vehicles"\n'
          '"id","name","type","fuelCategory","registrationNo","tankCapacity",'
          '"claimedMileage","insuranceExpiry","pucExpiry","rcExpiry",'
          '"fitnessExpiry","engineOilIntervalKm","generalServiceIntervalDays"\n'
          '"refuels"\n'
          '"id","vehicleId","filledAt","odometer","quantity","pricePaid",'
          '"fullTank","variantId","variantOther","stationName","notes",'
          '"odometerOverride"\n'
          '"service_log"\n'
          '"id","vehicleId","template","performedAt","odometer","cost","note"\n'
          '"1","1","engineOil"\n',
        );
        expect(failureOf(result).field, 'service_log');
        expect(failureOf(result).reason, contains('Line 8'));
        expect(
          failureOf(result).reason,
          contains('expected 7 fields, found 3'),
        );
      },
    );

    test('an unknown service template cites its line', () {
      final result = DataBundleCsvReader.read(
        '"odolog","3"\n"vehicles"\n'
        '"id","name","type","fuelCategory","registrationNo","tankCapacity",'
        '"claimedMileage","insuranceExpiry","pucExpiry","rcExpiry",'
        '"fitnessExpiry","engineOilIntervalKm","generalServiceIntervalDays"\n'
        '"refuels"\n'
        '"id","vehicleId","filledAt","odometer","quantity","pricePaid",'
        '"fullTank","variantId","variantOther","stationName","notes",'
        '"odometerOverride"\n'
        '"service_log"\n'
        '"id","vehicleId","template","performedAt","odometer","cost","note"\n'
        '"1","1","chainLube","2026-01-01T00:00:00.000","100","",""\n',
      );
      expect(failureOf(result).reason, contains('Line 8'));
      expect(failureOf(result).reason, contains('chainLube'));
    });

    test('an expense row with the wrong number of fields cites its line', () {
      final result = DataBundleCsvReader.read(
        '"odolog","3"\n"vehicles"\n'
        '"id","name","type","fuelCategory","registrationNo","tankCapacity",'
        '"claimedMileage","insuranceExpiry","pucExpiry","rcExpiry",'
        '"fitnessExpiry","engineOilIntervalKm","generalServiceIntervalDays"\n'
        '"refuels"\n'
        '"id","vehicleId","filledAt","odometer","quantity","pricePaid",'
        '"fullTank","variantId","variantOther","stationName","notes",'
        '"odometerOverride"\n'
        '"service_log"\n'
        '"id","vehicleId","template","performedAt","odometer","cost","note"\n'
        '"expenses"\n'
        '"id","vehicleId","amount","date","odometer","category"\n'
        '"1","1","100"\n',
      );
      expect(failureOf(result).field, 'expenses');
      expect(failureOf(result).reason, contains('Line 10'));
      expect(failureOf(result).reason, contains('expected 6 fields, found 3'));
    });

    test('a non numeric expense amount cites its line', () {
      final result = DataBundleCsvReader.read(
        '"odolog","3"\n"vehicles"\n'
        '"id","name","type","fuelCategory","registrationNo","tankCapacity",'
        '"claimedMileage","insuranceExpiry","pucExpiry","rcExpiry",'
        '"fitnessExpiry","engineOilIntervalKm","generalServiceIntervalDays"\n'
        '"refuels"\n'
        '"id","vehicleId","filledAt","odometer","quantity","pricePaid",'
        '"fullTank","variantId","variantOther","stationName","notes",'
        '"odometerOverride"\n'
        '"service_log"\n'
        '"id","vehicleId","template","performedAt","odometer","cost","note"\n'
        '"expenses"\n'
        '"id","vehicleId","amount","date","odometer","category"\n'
        '"1","1","not a number","2026-01-01T00:00:00.000","","Repair"\n',
      );
      expect(failureOf(result).field, 'expenses');
      expect(failureOf(result).reason, contains('Line 10'));
      expect(failureOf(result).reason, contains('amount'));
    });

    test('a version 3 file missing the expenses section at end of file is '
        'rejected', () {
      final result = DataBundleCsvReader.read(
        '"odolog","3"\n"vehicles"\n'
        '"id","name","type","fuelCategory","registrationNo","tankCapacity",'
        '"claimedMileage","insuranceExpiry","pucExpiry","rcExpiry",'
        '"fitnessExpiry","engineOilIntervalKm","generalServiceIntervalDays"\n'
        '"refuels"\n'
        '"id","vehicleId","filledAt","odometer","quantity","pricePaid",'
        '"fullTank","variantId","variantOther","stationName","notes",'
        '"odometerOverride"\n'
        '"service_log"\n'
        '"id","vehicleId","template","performedAt","odometer","cost","note"\n',
      );
      expect(failureOf(result).field, 'expenses');
    });
  });
}

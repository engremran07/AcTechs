import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/utils/job_search_filter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const northwind = JobModel(
    id: 'a',
    invoiceNumber: 'INV-100',
    clientName: 'Northwind Services',
    clientContact: '+966 55 123 4567',
    technicianName: 'Ahsan Khan',
    companyName: 'Zain Telecom',
    note: 'Gate code 4455',
  );
  const southwind = JobModel(
    id: 'b',
    invoiceNumber: '200',
    clientName: 'Southwind Services',
    clientContact: '+92 300 765 4321',
    technicianName: 'Sara Ali',
    companyName: 'STC',
  );
  final jobs = [northwind, southwind];

  List<JobModel> search(String query) =>
      JobSearchFilter.apply(jobs, query: query);

  test('blank query returns the same list', () {
    expect(search(''), same(jobs));
    expect(search('   '), same(jobs));
  });

  test('matches normalized invoice number with or without INV prefix', () {
    expect(search('inv-100'), [northwind]);
    expect(search('100'), [northwind]);
    expect(search('INV 200'), [southwind]);
  });

  test('matches client, technician, company and note text', () {
    expect(search('NORTHWIND'), [northwind]);
    expect(search('sara ali'), [southwind]);
    expect(search('zain'), [northwind]);
    expect(search('gate code'), [northwind]);
  });

  test('matches contact digits ignoring punctuation', () {
    expect(search('966-55 123'), [northwind]);
    expect(search('(300) 765'), [southwind]);
  });

  test('text queries containing a digit do not match phone digits', () {
    expect(search('a7'), isEmpty);
  });

  test('Urdu and Arabic digits match Western digits and vice versa', () {
    expect(search('١٠٠'), [northwind]);
    expect(search('۹۶۶ ۵۵ ۱۲۳'), [northwind]);
    expect(search('٣٠٠٧٦٥'), [southwind]);

    const arabicStored = JobModel(
      invoiceNumber: '٣٠٠',
      clientName: 'Client',
      clientContact: '٠٥٥ ٩٩٩',
    );
    expect(JobSearchFilter.apply([arabicStored], query: '300'), [arabicStored]);
    expect(JobSearchFilter.apply([arabicStored], query: '055999'), [
      arabicStored,
    ]);
  });

  test('matches() agrees with apply()', () {
    expect(JobSearchFilter.matches(northwind, 'northwind'), isTrue);
    expect(JobSearchFilter.matches(southwind, 'northwind'), isFalse);
    expect(JobSearchFilter.matches(southwind, ''), isTrue);
  });
}

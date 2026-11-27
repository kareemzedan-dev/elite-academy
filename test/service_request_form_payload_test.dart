import 'package:elite_academy/features/orders/domain/repositories/orders_repository.dart';
import 'package:elite_academy/features/orders/domain/usecases/create_order_usecase.dart';
import 'package:elite_academy/features/services/data/models/service_model.dart';
import 'package:elite_academy/features/services/domain/entities/service_item.dart';
import 'package:elite_academy/features/services/presentation/cubits/service_request_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

class _OrdersRepo extends Fake implements OrdersRepository {}

ServiceItem _quoteService(List<ServiceFormField> fields) {
  return ServiceItem(
    id: '6ab3b85fc7f93596a64964ce',
    titleKey: 'مراجعة و تعديل المشاريع',
    imageAsset: 'placeholder',
    descriptionKey: '',
    pricingType: ServicePricingType.quote,
    formType: ServiceFormType.customQuote,
    detailsCtaKey: 'service_cta_send_request_details',
    requestFormFields: fields,
  );
}

ServiceRequestCubit _cubit(ServiceItem service) {
  return ServiceRequestCubit(
    service: service,
    createOrderUseCase: CreateOrderUseCase(_OrdersRepo()),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('date schema type is a calendar field, candidate keys are not', () {
    expect(
      const ServiceFormField(key: 'deadline', type: 'date').isDate,
      isTrue,
    );
    expect(
      const ServiceFormField(key: 'candidate', type: 'text').isDate,
      isFalse,
    );
    expect(
      const ServiceFormField(key: 'preferred_date', type: 'text').isDate,
      isTrue,
    );
  });

  test('trims trailing spaces in request field keys', () {
    final model = ServiceModel.fromJson({
      '_id': 'svc-space',
      'title': 'Tutoring',
      'pricingType': 'per_session',
      'requestFormFieldsSchema': [
        {
          'key': 'number of students ',
          'label': 'عدد الطلاب في الحصة ',
          'type': 'select',
          'required': true,
          'options': ['1', '2'],
        },
      ],
    });
    expect(model.requestFormFields.single.key, 'number of students');
  });

  test('unwraps nested service detail payload', () {
    final model = ServiceModel.fromJson({
      'tutoringMaterials': const [],
      'service': {
        '_id': 'svc-nested',
        'title': 'Nested service',
        'pricingType': 'quote',
        'requestFormFieldsSchema': [
          {'key': 'topic', 'label': 'Topic', 'type': 'text', 'required': true},
        ],
      },
    });
    expect(model.id, 'svc-nested');
    expect(model.requestFormFields.map((f) => f.key), ['topic']);
  });

  test('parses backend key and schema id separately from Arabic labels', () {
    final model = ServiceModel.fromJson({
      '_id': 'svc1',
      'title': 'Quote service',
      'pricingType': 'quote',
      'requestFormFieldsSchema': [
        {
          '_id': 'id-topic',
          'key': 'topic',
          'label': 'المطلوب',
          'type': 'textarea',
          'required': true,
        },
        {
          '_id': 'id-scope',
          'key': 'scope',
          'label': 'المطلوب',
          'type': 'text',
          'required': false,
        },
        {
          '_id': 'id-date',
          'key': 'الموعد',
          'label': 'الموعد',
          'type': 'date',
          'required': true,
        },
        {
          '_id': 'id-notes',
          'key': 'ملاحظات',
          'label': 'ملاحظات',
          'type': 'textarea',
          'required': false,
        },
      ],
    });

    expect(
      model.requestFormFields.map((field) => field.key).toList(),
      ['topic', 'scope', 'الموعد', 'ملاحظات'],
    );
    expect(
      model.requestFormFields.map((field) => field.schemaId).toList(),
      ['id-topic', 'id-scope', 'id-date', 'id-notes'],
    );
    expect(
      model.requestFormFields.map((field) => field.label).toList(),
      ['المطلوب', 'المطلوب', 'الموعد', 'ملاحظات'],
    );
    expect(model.requestFormFields[0].required, isTrue);
    expect(model.requestFormFields[1].required, isFalse);
  });

  test(
    'payload includes both المطلوب fields when schema keys distinguish them',
    () async {
      final topic = const ServiceFormField(
        key: 'topic',
        schemaId: 'id-topic',
        label: 'المطلوب',
        type: 'textarea',
        required: true,
      );
      final scope = const ServiceFormField(
        key: 'scope',
        schemaId: 'id-scope',
        label: 'المطلوب',
        type: 'text',
        required: false,
      );
      final date = const ServiceFormField(
        key: 'الموعد',
        schemaId: 'id-date',
        label: 'الموعد',
        type: 'date',
        required: true,
      );
      final notes = const ServiceFormField(
        key: 'ملاحظات',
        schemaId: 'id-notes',
        label: 'ملاحظات',
        type: 'textarea',
        required: false,
      );
      final cubit = _cubit(_quoteService([topic, scope, date, notes]));
      addTearDown(cubit.close);

      cubit.controllerFor(topic).text = 'first requirement';
      cubit.controllerFor(scope).text = 'second requirement';
      cubit.setFieldValue(date.instanceId, '2026-10-21');
      cubit.controllerFor(notes).text = 'optional notes';

      final payload = cubit.buildRequestFields();
      expect(payload, isNotNull);
      expect(payload!.keys, containsAll(['topic', 'scope', 'الموعد', 'ملاحظات']));
      expect(payload['topic'], 'first requirement');
      expect(payload['scope'], 'second requirement');
      expect(payload['الموعد'], '2026-10-21');
      expect(payload['ملاحظات'], 'optional notes');
    },
  );

  test(
    'duplicate backend key المطلوب still sends a non-empty value',
    () async {
      final first = const ServiceFormField(
        key: 'المطلوب',
        schemaId: 'id-a',
        label: 'المطلوب',
        required: false,
      );
      final second = const ServiceFormField(
        key: 'المطلوب',
        schemaId: 'id-b',
        label: 'المطلوب',
        required: false,
      );
      final date = const ServiceFormField(
        key: 'الموعد',
        schemaId: 'id-date',
        type: 'date',
        required: true,
      );
      final notes = const ServiceFormField(
        key: 'ملاحظات',
        schemaId: 'id-notes',
        required: false,
      );
      final cubit = _cubit(_quoteService([first, second, date, notes]));
      addTearDown(cubit.close);

      cubit.controllerFor(first).text = 'need from first field';
      cubit.controllerFor(second).text = 'need from second field';
      cubit.setFieldValue(date.instanceId, '2026-10-21');
      cubit.controllerFor(notes).text = 'notes';

      final payload = cubit.buildRequestFields();
      expect(payload, isNotNull);
      expect(payload!.containsKey('المطلوب'), isTrue);
      expect(payload['المطلوب'], 'need from first field');
      expect(payload.keys, containsAll(['المطلوب', 'الموعد', 'ملاحظات']));

      cubit.controllerFor(first).text = '';
      final fromSecond = cubit.buildRequestFields();
      expect(fromSecond?['المطلوب'], 'need from second field');
    },
  );

  test('empty optional fields are omitted; required empty blocks payload', () {
    final requiredField = const ServiceFormField(
      key: 'topic',
      schemaId: 'id-topic',
      label: 'المطلوب',
      required: true,
    );
    final optionalField = const ServiceFormField(
      key: 'ملاحظات',
      schemaId: 'id-notes',
      required: false,
    );
    final cubit = _cubit(_quoteService([requiredField, optionalField]));
    addTearDown(cubit.close);

    expect(cubit.buildRequestFields(), isNull);

    cubit.controllerFor(requiredField).text = 'needed';
    final payload = cubit.buildRequestFields();
    expect(payload, isNotNull);
    expect(payload!.keys, ['topic']);
    expect(payload.containsKey('ملاحظات'), isFalse);
  });

  test('optional file fields are omitted until a file is attached', () {
    final review = const ServiceFormField(
      key: 'المطلوب',
      schemaId: '0::المطلوب',
      label: 'المشروع المراد مراجعته',
      type: 'file',
      required: false,
    );
    final edit = const ServiceFormField(
      key: 'المطلوب',
      schemaId: '1::المطلوب',
      label: 'المشروع المراد التعديل عليه',
      type: 'file',
      required: false,
    );
    final date = const ServiceFormField(
      key: 'الموعد',
      schemaId: '2::الموعد',
      type: 'date',
      required: true,
    );
    final notes = const ServiceFormField(
      key: 'ملاحظات',
      schemaId: '3::ملاحظات',
      type: 'textarea',
      required: true,
    );
    final cubit = _cubit(_quoteService([review, edit, date, notes]));
    addTearDown(cubit.close);

    cubit.setFieldValue(date.instanceId, '2026-10-21');
    cubit.controllerFor(notes).text = 'notes';

    final withoutFiles = cubit.buildRequestFields();
    expect(withoutFiles, isNotNull);
    expect(withoutFiles!.keys, ['الموعد', 'ملاحظات']);

    cubit.attachFieldFile(review, XFile('review.pdf', name: 'review.pdf'));
    cubit.attachFieldFile(edit, XFile('edit.pdf', name: 'edit.pdf'));
    final withFiles = cubit.buildRequestFields();
    expect(withFiles, isNotNull);
    expect(withFiles!.keys, containsAll(['المطلوب', 'الموعد', 'ملاحظات']));
    expect(withFiles['المطلوب'], 'review.pdf');
    expect(cubit.attachmentFromPickedFile()?.filename, 'review.pdf');
    expect(cubit.extraAttachmentsFromPickedFiles().map((f) => f.filename), [
      'edit.pdf',
    ]);
  });
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'crm_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ServiceApplication _$ServiceApplicationFromJson(Map<String, dynamic> json) => _ServiceApplication(
  id: json['id'] as String,
  customerId: json['customerId'] as String,
  service: json['service'] as String,
  portal: json['portal'] as String? ?? '',
  referenceNumber: json['referenceNumber'] as String? ?? '',
  status: json['status'] == null
      ? ApplicationStatus.draft
      : const ApplicationStatusConverter().fromJson(json['status'] as String),
  submittedOn: json['submittedOn'] == null ? null : DateTime.parse(json['submittedOn'] as String),
  expectedOn: json['expectedOn'] == null ? null : DateTime.parse(json['expectedOn'] as String),
  serviceChargePaise: (json['serviceChargePaise'] as num?)?.toInt() ?? 0,
  governmentFeePaise: (json['governmentFeePaise'] as num?)?.toInt() ?? 0,
  notes: json['notes'] as String? ?? '',
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  closedOn: json['closedOn'] == null ? null : DateTime.parse(json['closedOn'] as String),
);

Map<String, dynamic> _$ServiceApplicationToJson(_ServiceApplication instance) => <String, dynamic>{
  'id': instance.id,
  'customerId': instance.customerId,
  'service': instance.service,
  'portal': instance.portal,
  'referenceNumber': instance.referenceNumber,
  'status': const ApplicationStatusConverter().toJson(instance.status),
  'submittedOn': instance.submittedOn?.toIso8601String(),
  'expectedOn': instance.expectedOn?.toIso8601String(),
  'serviceChargePaise': instance.serviceChargePaise,
  'governmentFeePaise': instance.governmentFeePaise,
  'notes': instance.notes,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'closedOn': instance.closedOn?.toIso8601String(),
};

_CustomerReminder _$CustomerReminderFromJson(Map<String, dynamic> json) => _CustomerReminder(
  id: json['id'] as String,
  customerId: json['customerId'] as String,
  applicationId: json['applicationId'] as String?,
  dueAt: DateTime.parse(json['dueAt'] as String),
  note: json['note'] as String? ?? '',
  doneAt: json['doneAt'] == null ? null : DateTime.parse(json['doneAt'] as String),
  notifiedAt: json['notifiedAt'] == null ? null : DateTime.parse(json['notifiedAt'] as String),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$CustomerReminderToJson(_CustomerReminder instance) => <String, dynamic>{
  'id': instance.id,
  'customerId': instance.customerId,
  'applicationId': instance.applicationId,
  'dueAt': instance.dueAt.toIso8601String(),
  'note': instance.note,
  'doneAt': instance.doneAt?.toIso8601String(),
  'notifiedAt': instance.notifiedAt?.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
};

_BillItem _$BillItemFromJson(Map<String, dynamic> json) => _BillItem(
  description: json['description'] as String,
  amountPaise: (json['amountPaise'] as num).toInt(),
  quantity: (json['quantity'] as num?)?.toInt() ?? 1,
  unitPaise: (json['unitPaise'] as num?)?.toInt(),
  kind: $enumDecodeNullable(_$BillLineKindEnumMap, _readKind(json, 'kind')) ?? BillLineKind.service,
  serviceId: json['serviceId'] as String?,
);

Map<String, dynamic> _$BillItemToJson(_BillItem instance) => <String, dynamic>{
  'description': instance.description,
  'amountPaise': instance.amountPaise,
  'quantity': instance.quantity,
  'unitPaise': instance.unitPaise,
  'kind': _$BillLineKindEnumMap[instance.kind]!,
  'serviceId': instance.serviceId,
};

const _$BillLineKindEnumMap = {BillLineKind.service: 'service', BillLineKind.govtFee: 'govtFee'};

_CustomerBill _$CustomerBillFromJson(Map<String, dynamic> json) => _CustomerBill(
  id: json['id'] as String,
  customerId: json['customerId'] as String?,
  applicationId: json['applicationId'] as String?,
  number: (json['number'] as num).toInt(),
  items: (json['items'] as List<dynamic>).map((e) => BillItem.fromJson(e as Map<String, dynamic>)).toList(),
  billedOn: DateTime.parse(json['billedOn'] as String),
  note: json['note'] as String? ?? '',
  createdAt: DateTime.parse(json['createdAt'] as String),
  fromApplicationFees: json['fromApplicationFees'] as bool? ?? false,
  walkInName: json['walkInName'] as String? ?? '',
  discountPaise: (json['discountPaise'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$CustomerBillToJson(_CustomerBill instance) => <String, dynamic>{
  'id': instance.id,
  'customerId': instance.customerId,
  'applicationId': instance.applicationId,
  'number': instance.number,
  'items': instance.items.map((e) => e.toJson()).toList(),
  'billedOn': instance.billedOn.toIso8601String(),
  'note': instance.note,
  'createdAt': instance.createdAt.toIso8601String(),
  'fromApplicationFees': instance.fromApplicationFees,
  'walkInName': instance.walkInName,
  'discountPaise': instance.discountPaise,
};

_CustomerPayment _$CustomerPaymentFromJson(Map<String, dynamic> json) => _CustomerPayment(
  id: json['id'] as String,
  customerId: json['customerId'] as String?,
  billId: json['billId'] as String,
  amountPaise: (json['amountPaise'] as num).toInt(),
  method: $enumDecodeNullable(_$PaymentMethodEnumMap, json['method']) ?? PaymentMethod.cash,
  reference: json['reference'] as String? ?? '',
  note: json['note'] as String? ?? '',
  receivedAt: DateTime.parse(json['receivedAt'] as String),
);

Map<String, dynamic> _$CustomerPaymentToJson(_CustomerPayment instance) => <String, dynamic>{
  'id': instance.id,
  'customerId': instance.customerId,
  'billId': instance.billId,
  'amountPaise': instance.amountPaise,
  'method': _$PaymentMethodEnumMap[instance.method]!,
  'reference': instance.reference,
  'note': instance.note,
  'receivedAt': instance.receivedAt.toIso8601String(),
};

const _$PaymentMethodEnumMap = {
  PaymentMethod.cash: 'cash',
  PaymentMethod.upi: 'upi',
  PaymentMethod.card: 'card',
  PaymentMethod.bank: 'bank',
  PaymentMethod.wallet: 'wallet',
  PaymentMethod.other: 'other',
};

_CustomerNote _$CustomerNoteFromJson(Map<String, dynamic> json) => _CustomerNote(
  id: json['id'] as String,
  customerId: json['customerId'] as String,
  text: json['text'] as String,
  pinned: json['pinned'] as bool? ?? false,
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$CustomerNoteToJson(_CustomerNote instance) => <String, dynamic>{
  'id': instance.id,
  'customerId': instance.customerId,
  'text': instance.text,
  'pinned': instance.pinned,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};

_CustomerFile _$CustomerFileFromJson(Map<String, dynamic> json) => _CustomerFile(
  id: json['id'] as String,
  customerId: json['customerId'] as String,
  fileName: json['fileName'] as String,
  title: json['title'] as String? ?? '',
  note: json['note'] as String? ?? '',
  kind: $enumDecodeNullable(_$CustomerFileKindEnumMap, json['kind']) ?? CustomerFileKind.other,
  sizeBytes: (json['sizeBytes'] as num).toInt(),
  addedAt: DateTime.parse(json['addedAt'] as String),
  expiresAt: json['expiresAt'] == null ? null : DateTime.parse(json['expiresAt'] as String),
);

Map<String, dynamic> _$CustomerFileToJson(_CustomerFile instance) => <String, dynamic>{
  'id': instance.id,
  'customerId': instance.customerId,
  'fileName': instance.fileName,
  'title': instance.title,
  'note': instance.note,
  'kind': _$CustomerFileKindEnumMap[instance.kind]!,
  'sizeBytes': instance.sizeBytes,
  'addedAt': instance.addedAt.toIso8601String(),
  'expiresAt': instance.expiresAt?.toIso8601String(),
};

const _$CustomerFileKindEnumMap = {
  CustomerFileKind.image: 'image',
  CustomerFileKind.pdf: 'pdf',
  CustomerFileKind.other: 'other',
};

_CustomerEvent _$CustomerEventFromJson(Map<String, dynamic> json) => _CustomerEvent(
  id: json['id'] as String,
  customerId: json['customerId'] as String,
  kind: $enumDecode(_$CustomerEventKindEnumMap, json['kind']),
  text: json['text'] as String,
  at: DateTime.parse(json['at'] as String),
);

Map<String, dynamic> _$CustomerEventToJson(_CustomerEvent instance) => <String, dynamic>{
  'id': instance.id,
  'customerId': instance.customerId,
  'kind': _$CustomerEventKindEnumMap[instance.kind]!,
  'text': instance.text,
  'at': instance.at.toIso8601String(),
};

const _$CustomerEventKindEnumMap = {
  CustomerEventKind.created: 'created',
  CustomerEventKind.updated: 'updated',
  CustomerEventKind.formFilled: 'formFilled',
  CustomerEventKind.applicationAdded: 'applicationAdded',
  CustomerEventKind.applicationUpdated: 'applicationUpdated',
  CustomerEventKind.applicationStatus: 'applicationStatus',
  CustomerEventKind.applicationDeleted: 'applicationDeleted',
  CustomerEventKind.billAdded: 'billAdded',
  CustomerEventKind.billDeleted: 'billDeleted',
  CustomerEventKind.paymentReceived: 'paymentReceived',
  CustomerEventKind.paymentDeleted: 'paymentDeleted',
  CustomerEventKind.noteAdded: 'noteAdded',
  CustomerEventKind.reminderAdded: 'reminderAdded',
  CustomerEventKind.reminderDone: 'reminderDone',
  CustomerEventKind.fileAdded: 'fileAdded',
  CustomerEventKind.fileDeleted: 'fileDeleted',
  CustomerEventKind.fileExported: 'fileExported',
};

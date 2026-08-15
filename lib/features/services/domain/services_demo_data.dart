import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/services/domain/entities/service_item.dart';

class ServicesDemoData {
  ServicesDemoData._();

  static const List<ServiceItem> items = [
    ServiceItem(
      id: 'university_projects',
      titleKey: 'service_university_projects_title',
      imageAsset: AssetsManager.serviceUniversityProjects,
      descriptionKey: 'service_university_projects_desc',
      pricingType: ServicePricingType.quote,
      formType: ServiceFormType.customQuote,
      detailsCtaKey: 'service_cta_send_project_details',
      infoBoxKey: 'service_university_projects_info',
      formTitleKey: 'service_custom_request_title',
      formSubmitKey: 'service_cta_send_request',
      descriptionLabelKey: 'service_form_specialty_label',
      descriptionHintKey: 'service_form_specialty_hint',
      uploadLabelKey: 'service_form_upload_instructions_label',
      uploadHintTitleKey: 'service_form_upload_instructions_title',
    ),
    ServiceItem(
      id: 'thesis_proofreading',
      titleKey: 'service_thesis_title',
      imageAsset: AssetsManager.serviceThesisProofreading,
      descriptionKey: 'service_thesis_desc',
      pricingType: ServicePricingType.fixed,
      formType: ServiceFormType.thesis,
      startingPrice: '40.00',
      detailsCtaKey: 'service_cta_order_now',
      detailRows: [
        ServiceDetailRow(
          labelKey: 'service_row_expected_duration',
          valueKey: 'service_thesis_duration_value',
        ),
        ServiceDetailRow(
          labelKey: 'service_row_service_price',
          valueKey: 'service_thesis_pages_value',
        ),
        ServiceDetailRow(
          labelKey: 'service_row_delivery_format',
          valueKey: 'service_thesis_delivery_value',
        ),
      ],
      formTitleKey: 'service_request_title',
      formSubmitKey: 'service_request_continue_payment',
      descriptionLabelKey: 'service_form_thesis_title_label',
      descriptionHintKey: 'service_form_thesis_title_hint',
      uploadLabelKey: 'service_form_upload_thesis_label',
      uploadHintTitleKey: 'service_form_upload_thesis_file',
    ),
    ServiceItem(
      id: 'private_lessons',
      titleKey: 'service_lessons_title',
      imageAsset: AssetsManager.servicePrivateLessons,
      descriptionKey: 'service_lessons_desc',
      pricingType: ServicePricingType.fixed,
      formType: ServiceFormType.lessons,
      listPrice: '40.00',
      startingPrice: '15.00',
      detailsCtaKey: 'service_cta_book_session',
      detailRows: [
        ServiceDetailRow(
          labelKey: 'service_row_levels',
          valueKey: 'service_lessons_levels_value',
        ),
        ServiceDetailRow(
          labelKey: 'service_row_session_mode',
          valueKey: 'service_lessons_mode_value',
        ),
        ServiceDetailRow(
          labelKey: 'service_row_price',
          valueKey: 'service_lessons_price_value',
        ),
      ],
      formTitleKey: 'service_request_title',
      formSubmitKey: 'service_request_continue_payment',
    ),
    ServiceItem(
      id: 'powerpoint',
      titleKey: 'service_powerpoint_title',
      imageAsset: AssetsManager.servicePowerpoint,
      descriptionKey: 'service_powerpoint_desc',
      pricingType: ServicePricingType.quote,
      formType: ServiceFormType.customQuote,
      detailsCtaKey: 'service_cta_send_request_details',
      infoBoxKey: 'service_powerpoint_info',
      formTitleKey: 'service_custom_request_title',
      formSubmitKey: 'service_cta_send_request',
      descriptionLabelKey: 'service_form_presentation_label',
      descriptionHintKey: 'service_form_presentation_hint',
      uploadLabelKey: 'service_form_upload_reference_label',
      uploadHintTitleKey: 'service_form_upload_reference_title',
    ),
    ServiceItem(
      id: 'various_courses',
      titleKey: 'service_courses_title',
      imageAsset: AssetsManager.serviceVariousCourses,
      descriptionKey: 'service_courses_desc',
      pricingType: ServicePricingType.fixed,
      formType: ServiceFormType.customQuote,
      startingPrice: '40.00',
      detailsCtaKey: 'service_cta_order_now',
      infoBoxKey: 'service_courses_info',
      formTitleKey: 'service_request_title',
      formSubmitKey: 'service_request_continue_payment',
      descriptionLabelKey: 'service_form_course_need_label',
      descriptionHintKey: 'service_form_course_need_hint',
      uploadLabelKey: 'service_form_upload_reference_label',
      uploadHintTitleKey: 'service_form_upload_reference_title',
    ),
    ServiceItem(
      id: 'student_registration',
      titleKey: 'service_registration_title',
      imageAsset: AssetsManager.serviceStudentRegistration,
      descriptionKey: 'service_registration_desc',
      pricingType: ServicePricingType.quote,
      formType: ServiceFormType.customQuote,
      detailsCtaKey: 'service_cta_send_request_details',
      infoBoxKey: 'service_registration_info',
      formTitleKey: 'service_custom_request_title',
      formSubmitKey: 'service_cta_send_request',
      descriptionLabelKey: 'service_form_registration_label',
      descriptionHintKey: 'service_form_registration_hint',
      uploadLabelKey: 'service_form_upload_documents_label',
      uploadHintTitleKey: 'service_form_upload_documents_title',
    ),
  ];

  static ServiceItem byId(String id) {
    return items.firstWhere(
      (item) => item.id == id,
      orElse: () => items.first,
    );
  }
}

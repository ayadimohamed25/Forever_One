import 'package:flutter/material.dart';
import '../../domain/entities/customer_entity.dart';
import '../../domain/repositories/customer_repository.dart';
import '../pages/customer_form_page.dart';
import '../../../../core/router/screen_routes.dart';

/// Opens the customer form as a full page and returns what the user saved,
/// or null if they backed out.
/// Pushed on the root navigator, so the form covers the shell (no sidebar)
/// and has its own back button.
Future<CustomerInput?> openCustomerForm(
    BuildContext context, {
      CustomerEntity? existing,
    }) {
  return openScreen<CustomerInput>(context, existing == null ? '/customers/new' : '/customers/${existing.id}/edit', (_) => CustomerFormPage(existing: existing));
}
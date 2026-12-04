import 'package:flutter/material.dart';

/// Centralized icon management for the app
/// Uses Material Icons so no external icon package is required.
class AppIcons {
  // POS Icons
  static IconData get posSystem => Icons.shopping_cart;
  static IconData get product => Icons.inventory_2;
  static IconData get addToCart => Icons.add_shopping_cart;
  static IconData get cart => Icons.shopping_cart;
  static IconData get transaction => Icons.receipt_long;
  static IconData get cashRegister => Icons.point_of_sale;
  static IconData get payment => Icons.credit_card;
  static IconData get processTransaction => Icons.check_circle;

  // Inventory Icons
  static IconData get inventory => Icons.warehouse;
  static IconData get inventoryItem => Icons.inventory_2;
  static IconData get addStock => Icons.add_circle;
  static IconData get removeStock => Icons.remove_circle;
  static IconData get stock => Icons.inventory_2;
  static IconData get lowStock => Icons.warning_amber_rounded;
  static IconData get expiryDate => Icons.calendar_month;

  // Product Icons
  static IconData get productIcon => Icons.inventory_2;
  static IconData get productList => Icons.list;
  static IconData get addProduct => Icons.add;

  // Dashboard Icons
  static IconData get dashboard => Icons.dashboard;
  static IconData get analytics => Icons.bar_chart;
  static IconData get chart => Icons.trending_up;
  static IconData get statistics => Icons.timeline;
  static IconData get report => Icons.description;
  static IconData get pdf => Icons.picture_as_pdf;

  // Financial Icons
  static IconData get money => Icons.attach_money;
  static IconData get revenue => Icons.trending_up;
  static IconData get profit => Icons.arrow_circle_up;
  static IconData get cost => Icons.arrow_circle_down;
  static IconData get price => Icons.sell;

  // Action Icons
  static IconData get add => Icons.add;
  static IconData get edit => Icons.edit;
  static IconData get delete => Icons.delete;
  static IconData get save => Icons.save;
  static IconData get cancel => Icons.close;
  static IconData get check => Icons.check;
  static IconData get search => Icons.search;
  static IconData get filter => Icons.filter_list;
  static IconData get sort => Icons.swap_vert;

  // File Operations
  static IconData get upload => Icons.upload;
  static IconData get download => Icons.download;
  static IconData get export => Icons.download;
  static IconData get import => Icons.upload;
  static IconData get file => Icons.insert_drive_file;
  static IconData get folder => Icons.folder;
  static IconData get share => Icons.share;

  // Export/Import Format Icons
  static IconData get csv => Icons.table_chart;
  static IconData get json => Icons.code;
  static IconData get excel => Icons.grid_on;

  // Settings & Navigation
  static IconData get settings => Icons.settings;
  static IconData get backup => Icons.storage;
  static IconData get restore => Icons.restore;
  static IconData get menu => Icons.menu;
  static IconData get more => Icons.more_vert;
  static IconData get arrowRight => Icons.chevron_right;
  static IconData get arrowLeft => Icons.chevron_left;

  // Status Icons
  static IconData get success => Icons.check_circle;
  static IconData get error => Icons.cancel;
  static IconData get warning => Icons.warning_amber_rounded;
  static IconData get info => Icons.info;

  // Transaction Icons
  static IconData get transactionHistory => Icons.history;
  static IconData get receipt => Icons.receipt_long;
  static IconData get invoice => Icons.description;

  // Category Icons
  static IconData get category => Icons.folder;
  static IconData get tag => Icons.sell;

  // Notification Icons
  static IconData get notification => Icons.notifications;
  static IconData get notificationOff => Icons.notifications_off;

  // Barcode/Scanner Icons
  static IconData get barcode => Icons.qr_code_scanner;
  static IconData get scanner => Icons.qr_code_scanner;

  // Supplier Icons
  static IconData get supplier => Icons.local_shipping;
  static IconData get delivery => Icons.local_shipping;

  // Empty State Icons
  static IconData get empty => Icons.inbox;
  static IconData get emptyCart => Icons.shopping_cart;

  // Swap/Change Icons
  static IconData get swap => Icons.swap_horiz;
  static IconData get change => Icons.refresh;

  // Quantity Icons
  static IconData get quantity => Icons.numbers;
  static IconData get increase => Icons.add;
  static IconData get decrease => Icons.remove;
}

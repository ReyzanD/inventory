import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Centralized icon management for the app
/// Uses Lucide Icons for modern, POS-friendly icons
class AppIcons {
  // POS Icons
  static IconData get posSystem => LucideIcons.shoppingCart;
  static IconData get product => LucideIcons.package;
  static IconData get addToCart => LucideIcons.shoppingBag;
  static IconData get cart => LucideIcons.shoppingCart;
  static IconData get transaction => LucideIcons.receipt;
  static IconData get cashRegister => LucideIcons.calculator;
  static IconData get payment => LucideIcons.creditCard;
  static IconData get processTransaction => LucideIcons.checkCircle;
  
  // Inventory Icons
  static IconData get inventory => LucideIcons.warehouse;
  static IconData get inventoryItem => LucideIcons.box;
  static IconData get addStock => LucideIcons.plusCircle;
  static IconData get removeStock => LucideIcons.minusCircle;
  static IconData get stock => LucideIcons.package;
  static IconData get lowStock => LucideIcons.alertTriangle;
  static IconData get expiryDate => LucideIcons.calendar;
  
  // Product Icons
  static IconData get productIcon => LucideIcons.package;
  static IconData get productList => LucideIcons.list;
  static IconData get addProduct => LucideIcons.plus;
  
  // Dashboard Icons
  static IconData get dashboard => LucideIcons.layoutDashboard;
  static IconData get analytics => LucideIcons.barChart3;
  static IconData get chart => LucideIcons.trendingUp;
  static IconData get statistics => LucideIcons.activity;
  static IconData get report => LucideIcons.fileText;
  static IconData get pdf => LucideIcons.file;
  
  // Financial Icons
  static IconData get money => LucideIcons.dollarSign;
  static IconData get revenue => LucideIcons.trendingUp;
  static IconData get profit => LucideIcons.arrowUpCircle;
  static IconData get cost => LucideIcons.arrowDownCircle;
  static IconData get price => LucideIcons.tag;
  
  // Action Icons
  static IconData get add => LucideIcons.plus;
  static IconData get edit => LucideIcons.edit;
  static IconData get delete => LucideIcons.trash2;
  static IconData get save => LucideIcons.save;
  static IconData get cancel => LucideIcons.x;
  static IconData get check => LucideIcons.check;
  static IconData get search => LucideIcons.search;
  static IconData get filter => LucideIcons.filter;
  static IconData get sort => LucideIcons.arrowUpDown;
  
  // File Operations
  static IconData get upload => LucideIcons.upload;
  static IconData get download => LucideIcons.download;
  static IconData get export => LucideIcons.download;
  static IconData get import => LucideIcons.upload;
  static IconData get file => LucideIcons.file;
  static IconData get folder => LucideIcons.folder;
  static IconData get share => LucideIcons.share2;
  
  // Export/Import Format Icons
  static IconData get csv => LucideIcons.fileSpreadsheet;
  static IconData get json => LucideIcons.code;
  static IconData get excel => LucideIcons.fileSpreadsheet;
  
  // Settings & Navigation
  static IconData get settings => LucideIcons.settings;
  static IconData get backup => LucideIcons.database;
  static IconData get restore => LucideIcons.refreshCw;
  static IconData get menu => LucideIcons.menu;
  static IconData get more => LucideIcons.moreVertical;
  static IconData get arrowRight => LucideIcons.chevronRight;
  static IconData get arrowLeft => LucideIcons.chevronLeft;
  
  // Status Icons
  static IconData get success => LucideIcons.checkCircle;
  static IconData get error => LucideIcons.xCircle;
  static IconData get warning => LucideIcons.alertTriangle;
  static IconData get info => LucideIcons.info;
  
  // Transaction Icons
  static IconData get transactionHistory => LucideIcons.history;
  static IconData get receipt => LucideIcons.receipt;
  static IconData get invoice => LucideIcons.fileText;
  
  // Category Icons
  static IconData get category => LucideIcons.folder;
  static IconData get tag => LucideIcons.tag;
  
  // Notification Icons
  static IconData get notification => LucideIcons.bell;
  static IconData get notificationOff => LucideIcons.bellOff;
  
  // Barcode/Scanner Icons
  static IconData get barcode => LucideIcons.scanLine;
  static IconData get scanner => LucideIcons.scan;
  
  // Supplier Icons
  static IconData get supplier => LucideIcons.truck;
  static IconData get delivery => LucideIcons.package;
  
  // Empty State Icons
  static IconData get empty => LucideIcons.inbox;
  static IconData get emptyCart => LucideIcons.shoppingCart;
  
  // Swap/Change Icons
  static IconData get swap => LucideIcons.arrowLeftRight;
  static IconData get change => LucideIcons.refreshCw;
  
  // Quantity Icons
  static IconData get quantity => LucideIcons.hash;
  static IconData get increase => LucideIcons.plus;
  static IconData get decrease => LucideIcons.minus;
}


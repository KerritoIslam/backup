import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/product.dart';
import '../bloc/admin_products_bloc.dart';
import '../bloc/admin_products_event.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:amerli_app/core/config/injection.dart' as di;
import 'package:amerli_app/features/admin/categories/domain/repositories/admin_categories_repository.dart';
import 'package:amerli_app/features/admin/categories/domain/entities/category.dart';
import 'package:amerli_app/features/admin/brands/domain/repositories/admin_brands_repository.dart';
import 'package:amerli_app/features/admin/brands/domain/entities/brand.dart';
import '../../domain/repositories/admin_products_repository.dart';
// import 'package:amerli_app/utils/constants/app_colors.dart';
import 'package:amerli_app/core/utils/top_toast.dart';
import 'package:amerli_app/utils/constants/app_language.dart';

class AddProductPage extends StatefulWidget {
  final String? productId; // null for add, non-null for edit
  final Product? initialProduct; // optional pre-loaded product for instant hint display

  const AddProductPage({super.key, this.productId, this.initialProduct});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  int _currentStep = 0;
  final _formKey1 = GlobalKey<FormState>();
  final _formKey2 = GlobalKey<FormState>();
  // keys for individual form fields so we can read/show their errorText
  final GlobalKey<FormFieldState<String>> _nameFieldKey =
      GlobalKey<FormFieldState<String>>();
  final GlobalKey<FormFieldState<String>> _quantityFieldKey =
      GlobalKey<FormFieldState<String>>();
  final GlobalKey<FormFieldState<String>> _priceFieldKey =
      GlobalKey<FormFieldState<String>>();
  final GlobalKey<FormFieldState<String>> _availableQuantityFieldKey =
      GlobalKey<FormFieldState<String>>();
  // key to measure the form content height so the stepper can match it
  final GlobalKey _formContentKey = GlobalKey();
  double _formContentHeight = 0.0;
  // keys to measure the step labels inside the form so we can align circles
  final GlobalKey _step1LabelKey = GlobalKey();
  final GlobalKey _step2LabelKey = GlobalKey();
  double _labelCenterDistance = 0.0;

  // Step 1 fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String? _selectedBrandId; // Store brand ID
  String? _selectedBrandName; // Display name for selected brand
  bool _brandChanged = false; // true only when user explicitly picks a new brand
  final TextEditingController _quantityController = TextEditingController();
  String? _selectedCategoryId; // Store category ID
  String? _selectedCategoryName; // Display name for selected category
  bool _categoryChanged = false; // true only when user explicitly picks a new category
  // Cache of sub-categories loaded once for the selector
  List<_SelectableItem>? _cachedSubCategories;
  late final AdminCategoriesRepository _categoriesRepository;
  late final AdminBrandsRepository _brandsRepository;
  late final AdminProductsRepository _productsRepository;
  final List<String> _specifications = [];
  final TextEditingController _specController = TextEditingController();
  DateTime? _expirationDate;
  bool _isLoadingProduct = false;
  Product? _existingProduct;

  // Step 2 fields
  final TextEditingController _priceController = TextEditingController();
  // stock status is derived from available quantity; removed manual status field
  final TextEditingController _availableQuantityController =
      TextEditingController();
  final List<String> _images = [];
  // Map to store image URL -> ID for existing images
  final Map<String, int> _imageIds = {};
  // List to store deleted images for restoration UI: (url, id)
  final List<Map<String, dynamic>> _deletedImages = [];
  int _mainImageIndex = 0;

  @override
  void initState() {
    super.initState();
    _categoriesRepository = di.sl<AdminCategoriesRepository>();
    _brandsRepository = di.sl<AdminBrandsRepository>();
    _productsRepository = di.sl<AdminProductsRepository>();
    // Pre-fill brand/category names instantly from the passed product so the
    // fields show the correct hint before the async load finishes.
    final p = widget.initialProduct;
    if (p != null) {
      _selectedBrandId = p.brandId;
      if (p.brand.isNotEmpty) _selectedBrandName = p.brand;
      _selectedCategoryId = p.categoryId;
      if (p.category.isNotEmpty) _selectedCategoryName = p.category;
    }
    _initializeData();
  }

  Future<void> _initializeData() async {
    // Load product data if editing (no need to pre-load all brands/categories)
    if (widget.productId != null) {
      await _loadProductData();
    }
  }

  // Paginated category fetch used by the selector sheet.
  // Subcategories are loaded once and prepended on page 1.
  Future<List<_SelectableItem>> _fetchCategoryPage(
      String query, int page) async {
    if (_cachedSubCategories == null) {
      final subs = await _categoriesRepository.getSubCategories();
      _cachedSubCategories =
          subs.map((s) => _SelectableItem(id: s.id, name: s.name)).toList();
    }
    final cats = await _categoriesRepository.getCategories(
        query: query.isNotEmpty ? query : null, page: page, limit: 15);
    final catItems =
        cats.map((c) => _SelectableItem(id: c.id, name: c.name)).toList();
    if (page == 1) {
      final filteredSubs = query.isEmpty
          ? _cachedSubCategories!
          : _cachedSubCategories!
              .where((s) =>
                  s.name.toLowerCase().contains(query.toLowerCase()))
              .toList();
      return [...filteredSubs, ...catItems];
    }
    return catItems;
  }

  // Paginated brand fetch used by the selector sheet.
  Future<List<_SelectableItem>> _fetchBrandPage(
      String query, int page) async {
    final brands = await _brandsRepository.getAllBrands(page: page, limit: 20);
    return brands
        .map((b) => _SelectableItem(id: b.id, name: b.name))
        .toList();
  }

  Future<void> _loadProductData() async {
    if (widget.productId == null) return;

    setState(() => _isLoadingProduct = true);
    try {
      final product =
          await _productsRepository.getProductById(widget.productId!);
      setState(() {
        _existingProduct = product;
        // Pre-fill form fields
        _nameController.text = product.name;
        _descriptionController.text = product.description ?? '';
        // Use brandId / brand name directly from the product
        _selectedBrandId = product.brandId;
        if (product.brand.isNotEmpty) _selectedBrandName = product.brand;

        _quantityController.text = product.quantityPerLot.toString();

        // Use categoryId / category name directly from the product
        _selectedCategoryId = product.categoryId;
        if (product.category.isNotEmpty) _selectedCategoryName = product.category;

        _specifications.clear();
        _specifications.addAll(product.specifications);
        _expirationDate = product.expirationDate;
        _priceController.text = product.pricePerLot.toString();
        _availableQuantityController.text =
            product.availableQuantity.toString();

        // Add existing product images (URLs) to the images list
        _images.clear();
        _images.addAll(product.images);
        _mainImageIndex = product.mainImageIndex;

        // Map URLs to IDs if available
        _imageIds.clear();
        if (product.pictureIds != null &&
            product.pictureIds!.length == product.images.length) {
          for (int i = 0; i < product.images.length; i++) {
            _imageIds[product.images[i]] = product.pictureIds![i];
          }
        }

        _isLoadingProduct = false;
      });
    } catch (e) {
      setState(() => _isLoadingProduct = false);
      if (mounted) {
        TopToast.show(context, '${AppLanguage.loadingError}: $e',
            isError: true);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _specController.dispose();
    _priceController.dispose();
    _availableQuantityController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep == 0) {
      if (_formKey1.currentState!.validate()) {
        setState(() {
          _currentStep = 1;
        });
      }
    }
  }

  // previous-step helper removed (not used)

  Future<void> _pickImages() async {
    final ImagePicker picker = ImagePicker();
    final List<XFile> selectedImages = await picker.pickMultiImage();

    if (selectedImages.isNotEmpty) {
      setState(() {
        _images.addAll(selectedImages.map((xFile) => xFile.path).toList());
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      final image = _images[index];
      // If it's an existing image (has an ID), move to deleted list
      if (_imageIds.containsKey(image)) {
        _deletedImages.add({
          'url': image,
          'id': _imageIds[image],
        });
      }

      if (_mainImageIndex == index) {
        _mainImageIndex = 0;
      } else if (_mainImageIndex > index) {
        _mainImageIndex--;
      }
      _images.removeAt(index);
    });
  }

  void _restoreImage(int index) {
    setState(() {
      final deleted = _deletedImages[index];
      final url = deleted['url'] as String;
      // Add back to images
      _images.add(url);
      // Remove from deleted list
      _deletedImages.removeAt(index);
    });
  }

  void _setMainImage(int index) {
    setState(() {
      _mainImageIndex = index;
    });
  }

  void _addSpecification() {
    if (_specController.text.isNotEmpty) {
      setState(() {
        _specifications.add(_specController.text);
        _specController.clear();
      });
    }
  }

  void _removeSpecification(int index) {
    setState(() {
      _specifications.removeAt(index);
    });
  }

  void _saveProduct() {
    if (_formKey2.currentState!.validate()) {
      final bool isEditing = widget.productId != null;

      // For new products, validate that category and brand are selected
      if (!isEditing) {
        if (_selectedCategoryId == null) {
          TopToast.show(context, AppLanguage.pleaseSelectCategory,
              isError: true);
          return;
        }
        if (_selectedBrandId == null) {
          TopToast.show(context, AppLanguage.pleaseSelectBrand, isError: true);
          return;
        }
      }

      // Reorder images so main image is first
      final reorderedImages = <String>[];
      if (_images.isNotEmpty) {
        reorderedImages.add(_images[_mainImageIndex]);
        for (int i = 0; i < _images.length; i++) {
          if (i != _mainImageIndex) {
            reorderedImages.add(_images[i]);
          }
        }
      }

      // Generate ID for new products
      final String productId = widget.productId ??
          'PRD${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

      // Use the stored display names directly
      final String brandName = _selectedBrandName ?? '';
      final String categoryName = _selectedCategoryName ?? '';

      // Only include IDs in the request when the user actually changed them
      final String? categoryIdForRequest =
          isEditing ? (_categoryChanged ? _selectedCategoryId : null) : _selectedCategoryId;
      final String? brandIdForRequest =
          isEditing ? (_brandChanged ? _selectedBrandId : null) : _selectedBrandId;

      final product = Product(
        id: productId,
        name: _nameController.text,
        description: _descriptionController.text,
        category: categoryName, // Use category NAME
        brand: brandName, // Use brand NAME
        categoryId: categoryIdForRequest,
        brandId: brandIdForRequest,
        quantityPerLot: int.tryParse(_quantityController.text) ?? 0,
        specifications: _specifications,
        expirationDate: _expirationDate,
        pricePerLot: double.tryParse(_priceController.text) ?? 0.0,
        stockStatus: (int.tryParse(_availableQuantityController.text) ?? 0) > 0
            ? AppLanguage.inStock
            : AppLanguage.outOfStock,
        availableQuantity: int.tryParse(_availableQuantityController.text) ?? 0,
        images: reorderedImages, // Use reordered images with main image first
        mainImageIndex: 0, // Main image is now always at index 0
        picturesToDelete:
            _deletedImages.map((e) => e['id'] as int).toList(), // Explicit list
      );

      if (widget.productId == null) {
        context.read<AdminProductsBloc>().add(AdminProductsAddEvent(product));
      } else {
        context
            .read<AdminProductsBloc>()
            .add(AdminProductsUpdateEvent(product));
      }

      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // allow the scaffold to resize when the keyboard appears so available
      // constraints reflect the reduced viewport and children with Expanded
      // receive finite height constraints
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header (full width)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  // App-standard back button (SVG) to match product details page
                  InkWell(
                    onTap: () => context.pop(),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.tertiaryContainer,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: SvgPicture.asset(
                        'assets/icons/back_arrow.svg',
                        width: 16,
                        height: 16,
                        matchTextDirection: true,
                        color: Theme.of(context).colorScheme.onPrimary,
                        placeholderBuilder: (context) => Icon(
                          Icons.arrow_back,
                          size: 16,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Centered title
                  Expanded(
                    child: Center(
                      child: Text(
                        widget.productId == null
                            ? AppLanguage.add
                            : AppLanguage.edit,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content with side indicator
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // bottom padding so focused fields are visible above the keyboard
                  final bottomInset =
                      MediaQuery.of(context).viewInsets.bottom + 24.0;
                  // Schedule a post-frame measurement of the form content height
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _measureFormHeight();
                  });

                  // Use a vertical scroll view that contains a Row with two children
                  // so both stepper and form are part of the same scrollable area.
                  // Avoid Expanded inside the scroll (no vertical flex) to prevent
                  // unbounded constraints.
                  return SingleChildScrollView(
                    padding: EdgeInsets.only(
                      left: 12.0,
                      right: 16.0,
                      bottom: bottomInset,
                      top: 0,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Vertical Step Indicator on the left — fixed width
                        Container(
                          width: 40,
                          padding: const EdgeInsets.symmetric(
                              vertical: 24, horizontal: 8),
                          // build a column where the connector height matches the
                          // measured form content height (so it visually aligns)
                          child: _MeasuredStepper(
                            currentStep: _currentStep,
                            totalSteps: 2,
                            connectorHeight: _computedConnectorHeight(),
                          ),
                        ),

                        // small spacing between indicator and form column
                        const SizedBox(width: 6),

                        // Form Content container — give it the remaining width
                        SizedBox(
                          width: constraints.maxWidth -
                              40 -
                              6 -
                              28, // account for paddings
                          child: Container(
                            key: _formContentKey,
                            child: _currentStep == 0
                                ? _buildStep1()
                                : _buildStep2(),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Action Button (full width)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _currentStep == 0 ? _nextStep : _saveProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _currentStep == 0 ? AppLanguage.next : AppLanguage.save,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _measureFormHeight() {
    try {
      final ctx = _formContentKey.currentContext;
      if (ctx == null) return;
      final renderBox = ctx.findRenderObject() as RenderBox?;
      if (renderBox == null) return;
      final h = renderBox.size.height;
      if (h > 0 && (h - _formContentHeight).abs() > 0.5) {
        setState(() {
          _formContentHeight = h;
        });
      }
      // measure label centers distance if available
      final ctx1 = _step1LabelKey.currentContext;
      final ctx2 = _step2LabelKey.currentContext;
      if (ctx1 != null && ctx2 != null) {
        final rb1 = ctx1.findRenderObject() as RenderBox?;
        final rb2 = ctx2.findRenderObject() as RenderBox?;
        if (rb1 != null && rb2 != null) {
          final p1 = rb1.localToGlobal(Offset.zero);
          final p2 = rb2.localToGlobal(Offset.zero);
          final center1 = p1.dy + rb1.size.height / 2;
          final center2 = p2.dy + rb2.size.height / 2;
          final dist = (center2 - center1).abs();
          if (dist > 0 && (dist - _labelCenterDistance).abs() > 0.5) {
            setState(() {
              _labelCenterDistance = dist;
            });
          }
        }
      }
    } catch (_) {
      // ignore measurement errors
    }
  }

  double _computedConnectorHeight() {
    const double circleDiameter = 12.0;
    // Prefer label-measured center distance when available: connector is
    // centerDistance minus one circle diameter (distance between circle edges).
    if (_labelCenterDistance > 0.5) {
      final h =
          (_labelCenterDistance - circleDiameter).clamp(0.0, double.infinity);
      return h;
    }

    // fallback: use form height based heuristic
    final subtract =
        circleDiameter + 6.0 + 6.0 + circleDiameter; // circles + spacings
    final h = (_formContentHeight - subtract).clamp(0.0, double.infinity);
    return h;
  }

  Widget _buildStep1() {
    return Form(
      key: _formKey1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step label aligned with the first circle of the stepper
          const SizedBox(height: 24),
          Container(
            key: _step1LabelKey,
            child: Text(
              '${AppLanguage.step} 1',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.productId != null
                ? AppLanguage.generalInfoOptional
                : AppLanguage.generalInfo,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          if (widget.productId != null) ...[
            const SizedBox(height: 4),
            Text(
              AppLanguage.editFieldsHint,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          const SizedBox(height: 20),

          // Product Name
          _buildTextField(
            label: AppLanguage.productName,
            required: true,
            controller: _nameController,
            keyboardType: TextInputType.text,
            inputFormatters: null,
            fieldKey: _nameFieldKey,
          ),
          const SizedBox(height: 16),

          // Description
          _buildTextField(
            label: AppLanguage.description,
            required: false,
            controller: _descriptionController,
            keyboardType: TextInputType.multiline,
            maxLines: 3,
            inputFormatters: null,
          ),
          const SizedBox(height: 16),

          // Category Selector
          _buildPaginatedSelectorField(
            label: AppLanguage.category,
            required: true,
            hint: AppLanguage.selectCategory,
            title: AppLanguage.category,
            selectedId: _selectedCategoryId,
            selectedName: _selectedCategoryName,
            fetchPage: _fetchCategoryPage,
            onSelected: (id, name) {
              setState(() {
                _selectedCategoryId = id;
                _selectedCategoryName = name;
                _categoryChanged = true;
              });
            },
            validator: (value) {
              final bool isEditing = widget.productId != null;
              if (!isEditing && (value == null || value.isEmpty)) {
                return AppLanguage.categoryRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Brand Selector
          _buildPaginatedSelectorField(
            label: AppLanguage.brand,
            required: true,
            hint: AppLanguage.selectBrand,
            title: AppLanguage.brand,
            selectedId: _selectedBrandId,
            selectedName: _selectedBrandName,
            fetchPage: _fetchBrandPage,
            onSelected: (id, name) {
              setState(() {
                _selectedBrandId = id;
                _selectedBrandName = name;
                _brandChanged = true;
              });
            },
            validator: (value) {
              final bool isEditing = widget.productId != null;
              if (!isEditing && (value == null || value.isEmpty)) {
                return AppLanguage.brandRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Quantity per lot
          _buildTextField(
            label: AppLanguage.quantityPerBatch,
            required: true,
            controller: _quantityController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            fieldKey: _quantityFieldKey,
          ),
          const SizedBox(height: 16),

          // Specifications
          _buildLabel(AppLanguage.specifications),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  child: TextFormField(
                    controller: _specController,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      isDense: true,
                    ),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _addSpecification,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                child: Text('+ ${AppLanguage.add}'),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Specifications List
          if (_specifications.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _specifications.asMap().entries.map((entry) {
                return Chip(
                  label: Text(entry.value),
                  deleteIcon: const Icon(Icons.close, size: 18),
                  onDeleted: () => _removeSpecification(entry.key),
                  backgroundColor:
                      Theme.of(context).colorScheme.primary.withOpacity(0.1),
                );
              }).toList(),
            ),
          const SizedBox(height: 16),

          // Expiration Date
          _buildLabel(AppLanguage.expirationDate,
              hint: AppLanguage.dateFormatHint),
          const SizedBox(height: 8),
          InkWell(
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _expirationDate ?? DateTime.now(),
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 3650)),
              );
              if (date != null) {
                setState(() {
                  _expirationDate = date;
                });
              }
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _expirationDate == null
                        ? AppLanguage.dateFormatHint
                        : '${_expirationDate!.day}/${_expirationDate!.month}/${_expirationDate!.year}',
                    style: TextStyle(
                      color: _expirationDate == null
                          ? Colors.grey.shade500
                          : Colors.black,
                    ),
                  ),
                  Icon(Icons.calendar_today, color: Colors.grey.shade500),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return Form(
      key: _formKey2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step label aligned visually with the second circle of the stepper
          const SizedBox(height: 72),
          Container(
            key: _step2LabelKey,
            child: Text(
              '${AppLanguage.step} 2',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.productId != null
                ? AppLanguage.priceDetailsOptional
                : AppLanguage.priceDetails,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          if (widget.productId != null) ...[
            const SizedBox(height: 4),
            Text(
              AppLanguage.editFieldsHint,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          const SizedBox(height: 20),

          // Price per lot
          _buildTextField(
            label: AppLanguage.pricePerBatch,
            required: true,
            controller: _priceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            suffix: ' DZD',
            fieldKey: _priceFieldKey,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return AppLanguage.fieldRequired;
              }
              final price = double.tryParse(value);
              if (price == null) {
                return AppLanguage.invalidNumber;
              }
              if (price < 50) {
                return AppLanguage.minPriceRestriction;
              }
              return null;
            },
          ),
          const SizedBox(height: 24),

          Text(
            AppLanguage.stockAndAvailability,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 20),

          // Available Quantity
          _buildTextField(
            label: AppLanguage.availableQuantity,
            required: true,
            controller: _availableQuantityController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            fieldKey: _availableQuantityFieldKey,
          ),
          const SizedBox(height: 24),

          // Deleted Images Section
          _buildDeletedImagesSection(),

          // Images Section
          Text(
            AppLanguage.productImages,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 16),

          // Image Thumbnails
          if (_images.isNotEmpty)
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _images.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final isMain = index == _mainImageIndex;
                  return GestureDetector(
                    onTap: () => _showImagePreview(index),
                    child: Stack(
                      children: [
                        _buildImagePreview(index),
                        if (isMain)
                          Positioned(
                            top: 4,
                            left: 4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                AppLanguage.mainImage,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: InkWell(
                            onTap: () => _removeImage(index),
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

          const SizedBox(height: 16),

          // Upload Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _pickImages,
              icon: const Icon(Icons.upload_file),
              label: Text(AppLanguage.chooseFile),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildImagePreview(int index) {
    final imagePath = _images[index];
    final isMain = index == _mainImageIndex;
    final isRemote = imagePath.startsWith('http');

    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: isMain
            ? Border.all(color: Theme.of(context).colorScheme.primary, width: 2)
            : Border.all(color: Colors.grey.shade300),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: isRemote
            ? Image.network(
                imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                      child: Icon(Icons.broken_image, size: 30));
                },
              )
            : Image.file(
                File(imagePath),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                      child: Icon(Icons.broken_image, size: 30));
                },
              ),
      ),
    );
  }

  void _showImagePreview(int index) {
    final imagePath = _images[index];
    final isRemote = imagePath.startsWith('http');

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black87,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),

            // Image
            Expanded(
              child: Center(
                child: isRemote
                    ? Image.network(
                        imagePath,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.broken_image,
                              color: Colors.white, size: 50);
                        },
                      )
                    : Image.file(
                        File(imagePath),
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.broken_image,
                              color: Colors.white, size: 50);
                        },
                      ),
              ),
            ),

            // Set as Main Button
            if (index != _mainImageIndex)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      _setMainImage(index);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: Text(AppLanguage.setAsMainImage),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool required = false,
    String? hint,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? suffix,
    GlobalKey<FormFieldState<String>>? fieldKey,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    // If a FormField key was provided, prefer showing its error text in the
    // hint area above the input (so the input box doesn't change size).
    final String? fieldError = fieldKey?.currentState?.errorText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // show hint or error in the label area
        _buildLabel(label,
            required: required,
            hint: fieldError ?? hint,
            hintIsError: fieldError != null),
        const SizedBox(height: 6),
        SizedBox(
          height: maxLines > 1 ? null : 40,
          child: TextFormField(
            key: fieldKey,
            controller: controller,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            maxLines: maxLines,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: validator,
            onChanged: (_) {
              // rebuild parent so the label/hint can update when validation changes
              if (fieldKey != null) setState(() {});
            },
            decoration: InputDecoration(
              // hide the default error text (we render it in the hint area)
              errorStyle: const TextStyle(
                  height: 0, fontSize: 0, color: Colors.transparent),
              suffixText: suffix,
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
            ),
            style: const TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildDeletedImagesSection() {
    if (_deletedImages.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          AppLanguage.deletedImagesRestoreNote,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.red.shade700,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 80,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _deletedImages.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final url = _deletedImages[index]['url'] as String;
              return Stack(
                children: [
                  InkWell(
                    onTap: () => _restoreImage(index),
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade200),
                        image: DecorationImage(
                          image: NetworkImage(url),
                          fit: BoxFit.cover,
                          colorFilter: ColorFilter.mode(
                            Colors.white.withOpacity(0.6),
                            BlendMode.lighten,
                          ),
                        ),
                      ),
                      child: const Center(
                        child: Icon(Icons.restore, color: Colors.red),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildLabel(String text,
      {bool required = false, String? hint, bool hintIsError = false}) {
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        if (required)
          const Text(
            ' *',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),
        if (hint != null) ...[
          const Spacer(),
          Text(
            hint,
            style: TextStyle(
              fontSize: 12,
              color: hintIsError ? Colors.red : Colors.grey.shade500,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }

  /// A tappable field that opens a paginated searchable bottom-sheet selector.
  Widget _buildPaginatedSelectorField({
    required String label,
    required bool required,
    required String hint,
    required String title,
    required String? selectedId,
    required String? selectedName,
    required Future<List<_SelectableItem>> Function(String query, int page)
        fetchPage,
    required void Function(String id, String name) onSelected,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label, required: required),
        const SizedBox(height: 8),
        FormField<String>(
          initialValue: selectedId,
          validator: validator,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          builder: (state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () async {
                    final result =
                        await showModalBottomSheet<_SelectableItem>(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => _PaginatedSelectorSheet(
                        title: title,
                        fetchPage: fetchPage,
                        initialSelection: (selectedId != null &&
                                selectedName != null)
                            ? _SelectableItem(
                                id: selectedId, name: selectedName)
                            : null,
                      ),
                    );
                    if (result != null) {
                      onSelected(result.id, result.name);
                      state.didChange(result.id);
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: state.hasError
                            ? Colors.red
                            : Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            selectedName ?? hint,
                            style: TextStyle(
                              color: selectedName == null
                                  ? Colors.grey.shade500
                                  : Colors.black,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Icon(Icons.arrow_drop_down,
                            color: Colors.grey.shade600),
                      ],
                    ),
                  ),
                ),
                if (state.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, left: 12),
                    child: Text(
                      state.errorText!,
                      style:
                          const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _MeasuredStepper extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final double connectorHeight;

  const _MeasuredStepper({
    required this.currentStep,
    required this.totalSteps,
    required this.connectorHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildStepCircle(context, 0, currentStep >= 0),
        Container(
          width: 2,
          height: connectorHeight,
          color: currentStep >= 1
              ? Theme.of(context).colorScheme.primary
              : Colors.grey.shade300,
        ),
        _buildStepCircle(context, 1, currentStep >= 1),
      ],
    );
  }

  Widget _buildStepCircle(BuildContext context, int stepIndex, bool isActive) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive
            ? Theme.of(context).colorScheme.primary
            : Colors.transparent,
        border: Border.all(
          color: isActive
              ? Theme.of(context).colorScheme.primary
              : Colors.grey.shade300,
          width: 2,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared data class for paginated selectors
// ---------------------------------------------------------------------------
class _SelectableItem {
  final String id;
  final String name;
  const _SelectableItem({required this.id, required this.name});
}

// ---------------------------------------------------------------------------
// Paginated searchable bottom-sheet selector
// ---------------------------------------------------------------------------
class _PaginatedSelectorSheet extends StatefulWidget {
  final String title;
  final Future<List<_SelectableItem>> Function(String query, int page)
      fetchPage;
  final _SelectableItem? initialSelection;
  final int pageSize;

  const _PaginatedSelectorSheet({
    required this.title,
    required this.fetchPage,
    this.initialSelection,
    this.pageSize = 20,
  });

  @override
  State<_PaginatedSelectorSheet> createState() =>
      _PaginatedSelectorSheetState();
}

class _PaginatedSelectorSheetState extends State<_PaginatedSelectorSheet> {
  final ScrollController _scrollController = ScrollController();

  List<_SelectableItem> _items = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 1;
  _SelectableItem? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialSelection;
    _fetchNextPage();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_isLoading &&
        _hasMore &&
        _scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 120) {
      _fetchNextPage();
    }
  }

  Future<void> _fetchNextPage() async {
    if (_isLoading || !_hasMore) return;
    setState(() => _isLoading = true);
    try {
      final results =
          await widget.fetchPage('', _currentPage);
      if (!mounted) return;
      setState(() {
        _items.addAll(results);
        _hasMore = results.length >= widget.pageSize;
        _currentPage++;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.72,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 4),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              widget.title,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 4),
          // List
          Expanded(
            child: _items.isEmpty && !_isLoading
                ? Center(
                    child: Text(
                      AppLanguage.noDataAvailable,
                      style: TextStyle(color: Colors.grey.shade500),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    itemCount: _items.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _items.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                              child: CircularProgressIndicator()),
                        );
                      }
                      final item = _items[index];
                      final isSelected = _selected?.id == item.id;
                      return ListTile(
                        title: Text(item.name),
                        selected: isSelected,
                        selectedColor:
                            Theme.of(context).colorScheme.primary,
                        selectedTileColor: Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(0.06),
                        trailing: isSelected
                            ? Icon(Icons.check,
                                color: Theme.of(context)
                                    .colorScheme
                                    .primary)
                            : null,
                        onTap: () => Navigator.pop(context, item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

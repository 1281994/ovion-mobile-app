import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../services/supervisor_per_diems_service.dart';
import '../../../../models/supervisor_per_diem_model.dart';
import '../../../../models/supervisor_employee_model.dart';
import '../../../../widgets/custom_top_button.dart';
import '../../../../widgets/custom_alert_dialog.dart';
import 'supervisor_add_per_diems_screen.dart'; // Reuse for adding

class SupervisorPerDiemsCompleteScreen extends StatefulWidget {
  final SupervisorEmployee employee;

  const SupervisorPerDiemsCompleteScreen({
    super.key,
    required this.employee,
  });

  @override
  State<SupervisorPerDiemsCompleteScreen> createState() => _SupervisorPerDiemsCompleteScreenState();
}

class _SupervisorPerDiemsCompleteScreenState extends State<SupervisorPerDiemsCompleteScreen> {
  bool _isLoading = true;
  bool _showWarning = true;
  double _totalWeekly = 0.0;
  List<PerDiemItem> _perDiems = [];

  @override
  void initState() {
    super.initState();
    _fetchAllPerDiems();
  }

  Future<void> _fetchAllPerDiems() async {
    setState(() => _isLoading = true);
    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;

    if (token == null) {
      setState(() => _isLoading = false);
      return;
    }

    // First fetch to get total records
    final initialResponse = await SupervisorPerDiemsService.getByEmployee(
      token: token,
      hireId: widget.employee.hireId,
      pageNumber: 1,
      pageSize: 1, 
    );

    if (initialResponse != null) {
      final totalRecords = initialResponse.perDiems.totalRecords;
      
      if (totalRecords > 0) {
        // Fetch all records
        // If totalRecords is very large, this might be slow, but requirement is explicitly to get all
        final fullResponse = await SupervisorPerDiemsService.getByEmployee(
          token: token,
          hireId: widget.employee.hireId,
          pageNumber: 1,
          pageSize: totalRecords,
        );

        if (fullResponse != null && mounted) {
          setState(() {
            _totalWeekly = fullResponse.totalWeekly;
            _perDiems = fullResponse.perDiems.data;
            _isLoading = false;
          });
          return;
        }
      } else {
        // No records but success (week total might be 0)
         if (mounted) {
           setState(() {
             _totalWeekly = initialResponse.totalWeekly;
             _perDiems = [];
             _isLoading = false;
           });
           return;
         }
      }
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _navigateToAddPerDiem() {
    // Navigate to Add Per Diem screen (filtering only this employee)
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SupervisorAddPerDiemsScreen(
        hiresId: [widget.employee.hireId],
      ),
    ).then((result) {
      if (result == true) {
        _fetchAllPerDiems(); // Refresh list on return
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Dark background
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
             Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
               child: CustomTopButton(
                  text: 'Per Diems',
                  onTap: () => Navigator.pop(context),
                  icon: Icons.arrow_back,
                ),
             ),
            const SizedBox(height: 16),

            // Header Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.employee.workerName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total week per diems: \$ ${_totalWeekly.toStringAsFixed(0)}', // Showing integer part as in design
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      ElevatedButton(
                        onPressed: _navigateToAddPerDiem,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF47721),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        ),
                        child: const Text('Add Per Diem', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Warning Banner
            if (_showWarning)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFACC78), // Light Orange/Yellow
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Only per diems from the last 5 days can be edited or deleted to ensure data accuracy.',
                        style: TextStyle(
                            color: Color(0xFF8B5E00),
                            fontWeight: FontWeight.bold,
                            fontSize: 13),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.black),
                      onPressed: () {
                        setState(() {
                          _showWarning = false;
                        });
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    )
                  ],
                ),
              ),
            if (_showWarning) const SizedBox(height: 16),

            // List Header
            Container(
               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
               color: const Color(0xFF1E1E1E), // Slightly lighter header
               child: Row(
                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                 children: const [
                    Expanded(child: Text('DATE', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold))),
                    // Since it's expansion based, we just show Date as primary column in header? 
                    // The design shows columns: DATE, AMOUNT, COMMENT, REGISTERED BY, ACTIONS.
                    // But user asked for DROPDOWN representation instead of table.
                    // "en ves de crear una tabla vas e crear drop donde mostraras el campo de 'date' y al abrir el drop mostraras los demas campos".
                    // So effectively, the LIST HEADER isn't strictly necessary or should just imply "History"
                 ],
               ),
            ),

            // List
            Expanded(
              child: _isLoading 
                ? const Center(child: CircularProgressIndicator(color: Colors.orange))
                : _perDiems.isEmpty
                  ? const Center(child: Text('No per diems found', style: TextStyle(color: Colors.white)))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _perDiems.length,
                      itemBuilder: (context, index) {
                        return _PerDiemItemTile(
                          item: _perDiems[index],
                          onRefresh: _fetchAllPerDiems,
                          hiresId: [widget.employee.hireId],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PerDiemItemTile extends StatefulWidget {
  final PerDiemItem item;
  final VoidCallback onRefresh;
  final List<String> hiresId; // Need hireId for update call context if needed, but update endpoint takes perDiemId. Add screen needs hireId list.
  // Actually update endpoint in service needs hireId list? Yes: required List<String> hiresId.
  // So I need to pass hiresId (likely [employee.hireId]).

  const _PerDiemItemTile({
    required this.item,
    required this.onRefresh,
    required this.hiresId,
  });

  @override
  State<_PerDiemItemTile> createState() => _PerDiemItemTileState();
}

class _PerDiemItemTileState extends State<_PerDiemItemTile> {
  bool _isExpanded = false;

  Future<void> _handleDelete() async {
    showDialog(
      context: context,
      builder: (dialogContext) => CustomAlertDialog(
        title: 'Confirm deletion',
        message: 'Are you sure you want to delete this per diem?',
        icon: Icons.warning_amber_rounded,
        iconColor: Colors.red,
        cancelText: 'Cancel',
        okText: 'Delete',
        showCancel: true,
        buttonColor: Colors.red,
        onOk: () async {
          Navigator.pop(dialogContext); // Close alert
          
          final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
          final token = userProvider.usuario?.token;
          if (token == null) return;
          
          // Show loading or just wait? Better to prevent interaction.
          // For simplicity, I'll await.
          
          final error = await SupervisorPerDiemsService.deletePerDiem(
            token: token,
            perDiemId: widget.item.perDiemId,
          );

          if (mounted) {
             if (error == null) {
                // Success
                widget.onRefresh();
                
                 // Optional: Show success snackbar or simple logic
             } else {
                // Error
                 showDialog(
                  context: context,
                  builder: (ctx) => CustomAlertDialog(
                    title: 'Error',
                    message: error,
                    icon: Icons.error_outline,
                    iconColor: Colors.red,
                    onOk: () => Navigator.pop(ctx),
                  ),
                );
             }
          }
        },
      ),
    );
  }

  void _handleUpdate() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SupervisorAddPerDiemsScreen(
        hiresId: widget.hiresId,
        perDiemToEdit: widget.item,
      ),
    ).then((result) {
      if (result == true) {
        widget.onRefresh();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Format Date
    final dateStr = DateFormat('MM/dd/yyyy').format(widget.item.date);
    
    // Check if editable (within last 5 days)
    final now = DateTime.now();
    final difference = now.difference(widget.item.date).inDays;
    final isEditable = difference <= 5;

    return Column(
      children: [
        // Header (Orange)
        InkWell(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF47721), // Orange Header
              borderRadius: _isExpanded 
                  ? const BorderRadius.vertical(top: Radius.circular(12))
                  : BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                   child: Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       const Text(
                         'Date', 
                         style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.normal,
                         ),
                       ),
                        Text(
                          dateStr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                     ],
                   ),
                ),
                Icon(
                  _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
        
        // Expanded Details (Dark Body)
        if (_isExpanded)
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 8), // Gap after card
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E), // Dark background
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
              border: Border.all(color: const Color(0xFF333333)), 
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 _buildFieldBox('Date', text: dateStr),
                 
                 _buildFieldBox('Amount', text: '\$${widget.item.totalAmount.toStringAsFixed(0)}'),
                 
                 _buildFieldBox('Comment', text: widget.item.comment),
                 
                 _buildFieldBox('Registered', text: widget.item.createdByUser),
                 
                 const SizedBox(height: 16),
                 
                 // Actions
                 Column(
                   children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: isEditable ? _handleUpdate : null,
                          icon: const Icon(Icons.edit, size: 18),
                          label: const Text('Update'),
                          style: ElevatedButton.styleFrom(
                             backgroundColor: const Color(0xFFF47721), // Orange
                             disabledBackgroundColor: Colors.grey.shade800,
                             foregroundColor: Colors.white,
                             disabledForegroundColor: Colors.grey,
                             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                             padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: isEditable ? _handleDelete : null,
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: const Text('Delete'),
                          style: ElevatedButton.styleFrom(
                             backgroundColor: const Color(0xFFF47721), 
                             disabledBackgroundColor: Colors.grey.shade800,
                             foregroundColor: Colors.white,
                             disabledForegroundColor: Colors.grey,
                             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                             padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                   ],
                 )
              ],
            ),
          )
        else
          const SizedBox(height: 8), // Gap between unexpanded items
      ],
    );
  }

  Widget _buildFieldBox(String label, {String? text}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFFDA6C21), fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            text ?? '',
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../../../models/client_supervisor_model.dart';

class SupervisorProjectsModal extends StatelessWidget {
  final ClientSupervisor supervisor;

  const SupervisorProjectsModal({super.key, required this.supervisor});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Assigned Projects', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: 16),
            if (supervisor.assignedProjects.isEmpty)
              const Text('No projects assigned.', style: TextStyle(color: Colors.grey)),
            if (supervisor.assignedProjects.isNotEmpty)
              ...supervisor.assignedProjects.map((p) => ListTile(
                leading: const Icon(Icons.work_outline, color: Color(0xFFF07B1E)), // Orange
                title: Text(p.name),
                subtitle: Text('ID: ${p.projectId}', style: const TextStyle(fontSize: 10)),
              )),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF07B1E),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

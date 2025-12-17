import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pomodoro/ui/main_screen/bloc/resources_bloc/resources_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

class ResourcesWidget extends StatelessWidget {
  const ResourcesWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ResourcesBloc()..add(LoadResources()),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text(
            "My Resources",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        body: BlocBuilder<ResourcesBloc, ResourcesState>(
          builder: (context, state) {
            if (state is ResourcesLoading) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
              );
            }

            if (state is ResourcesLoaded) {
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildSectionHeader(
                    context, 
                    title: "Study Materials", 
                    category: "study", 
                    icon: Icons.auto_stories,
                  ),
                  const SizedBox(height: 10),
                  if (state.studyLinks.isEmpty) _buildEmptyState(),
                  ...state.studyLinks.map((link) => _LinkCard(url: link, category: "study")),

                  const SizedBox(height: 32),

                  _buildSectionHeader(
                    context, 
                    title: "Focus Music", 
                    category: "music", 
                    icon: Icons.headset_mic,
                  ),
                  const SizedBox(height: 10),
                  if (state.musicLinks.isEmpty) _buildEmptyState(),
                  ...state.musicLinks.map((link) => _LinkCard(url: link, category: "music")),
                ],
              );
            }

            return const Center(child: Text("Error loading resources"));
          },
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, {
    required String title, 
    required String category, 
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF6C63FF)),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        IconButton(
          onPressed: () => _showAddLinkDialog(context, category),
          icon: const Icon(Icons.add_circle, color: Color(0xFF6C63FF)),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return const Padding(
      padding: EdgeInsets.only(left: 32, top: 8),
      child: Text(
        "No links added yet",
        style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
      ),
    );
  }

  void _showAddLinkDialog(BuildContext context, String category) {
    final TextEditingController controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text("Add ${category == 'study' ? 'Study' : 'Music'} Link"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "https://..."),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                context.read<ResourcesBloc>().add(
                  AddResourceLink(category: category, url: controller.text),
                );
                Navigator.pop(dialogContext);
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }
}

class _LinkCard extends StatelessWidget {
  final String url;
  final String category;

  const _LinkCard({required this.url, required this.category});

  Future<void> _launchURL(BuildContext context) async {
    final Uri uri = Uri.parse(url);
    
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw 'Could not launch $url';
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open link: $url')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.grey.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        title: Text(
          url,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, color: Colors.blueAccent),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
          onPressed: () {
            _showDeleteConfirm(context);
          },
        ),
        onTap: () {
          _launchURL(context);
        },
      ),
    );
  }

  void _showDeleteConfirm(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Delete Link?"),
        content: const Text("Are you sure you want to remove this resource?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              context.read<ResourcesBloc>().add(
                DeleteResourceLink(category: category, url: url),
              );
              Navigator.pop(dialogContext);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
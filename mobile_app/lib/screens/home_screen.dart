import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/auth_service.dart';
import '../services/meeting_service.dart';
import '../models/meeting.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _meetingService = MeetingService();
  final _roomController = TextEditingController();
  bool _isLoading = false;

  void _createMeeting(bool audioOnly) async {
    setState(() => _isLoading = true);
    final auth = Provider.of<AuthService>(context, listen: false);
    final username = auth.username ?? 'Unknown';

    try {
      final meeting = await _meetingService.createMeeting(username);
      _showMeetingDialog(meeting, audioOnly);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _joinMeeting() async {
    final roomName = _roomController.text;
    if (roomName.isEmpty) return;

    setState(() => _isLoading = true);
    try {
      final meeting = await _meetingService.getMeeting(roomName);
      if (meeting != null) {
        _launchMeetingUrl(meeting.roomName);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Room not found')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _launchMeetingUrl(String roomName) async {
    final url = Uri.parse('https://meet.jit.si/$roomName');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not launch video call')));
    }
  }

  void _showMeetingDialog(Meeting meeting, bool audioOnly) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Meeting Created'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Room Name: ${meeting.roomName}'),
            SizedBox(height: 8),
            Text('Type: ${audioOnly ? "Audio Only" : "Video Call"}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Close')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _roomController.text = meeting.roomName;
              _joinMeeting();
            }, 
            child: Text('Join')
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final theme = Theme.of(context);
    final isWide = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Dashboard',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: theme.colorScheme.onSurface),
            onPressed: () {
              auth.logout();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, ${auth.username ?? "Guest"}',
                  style: theme.textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                SizedBox(height: 32),
                LayoutBuilder(
                  builder: (context, constraints) {
                    return Flex(
                      direction: isWide ? Axis.horizontal : Axis.vertical,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: isWide ? 1 : 0,
                          child: _buildActionCard(
                            context,
                            title: 'Create New Meeting',
                            subtitle: 'Start a new video conference instantly.',
                            children: [
                              ElevatedButton.icon(
                                onPressed: () => _createMeeting(false),
                                icon: Icon(Icons.videocam_rounded, size: 20),
                                label: Text('Start Video Call'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.primaryColor,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(double.infinity, 48),
                                ),
                              ),
                              SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: () => _createMeeting(true),
                                icon: Icon(Icons.mic_none_rounded, size: 20),
                                label: Text('Start Audio Call'),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: theme.colorScheme.surface,
                                  foregroundColor: theme.colorScheme.onSurface,
                                  side: BorderSide(color: theme.dividerColor),
                                  minimumSize: const Size(double.infinity, 48),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 24, height: 24),
                        Expanded(
                          flex: isWide ? 1 : 0,
                          child: _buildActionCard(
                            context,
                            title: 'Join Meeting',
                            subtitle: 'Enter a room name to join.',
                            children: [
                              TextField(
                                controller: _roomController,
                                style: TextStyle(color: theme.colorScheme.onSurface),
                                decoration: InputDecoration(
                                  labelText: 'Room Name',
                                  hintText: 'e.g. room-xxxx',
                                  prefixIcon: Icon(Icons.meeting_room_outlined),
                                ),
                              ),
                              SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: _joinMeeting,
                                child: Text('Join Call'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.primaryColor,
                                  minimumSize: const Size(double.infinity, 48),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
                if (_isLoading)
                  Padding(
                    padding: const EdgeInsets.only(top: 32.0),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, {required String title, required String subtitle, required List<Widget> children}) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title, 
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface
              ),
            ),
            SizedBox(height: 8),
            Text(
              subtitle, 
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6)
              ),
            ),
            SizedBox(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }
}

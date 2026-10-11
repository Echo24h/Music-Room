import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';
import 'package:app/core/router/app_router.dart';


class PermissionsPage extends StatefulWidget {

  const PermissionsPage({super.key});

  @override
  State<PermissionsPage> createState() {
    return _PermissionsPageState();
  }
}


class _PermissionsPageState extends State<PermissionsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  String _publicInfoVisibility = 'Everyone';

  bool _restrictListeningHistoryToFriends = true;

  bool _restrictStatusToFriends = true;

  String _musicPreferencesVisibility = 'Private';

  bool _isEventPublic = true;

  String _votingRightsMode = 'Open';

  double _geoRadiusMeters = 500;

  TimeOfDay _startTime = const TimeOfDay(hour: 16, minute: 0);

  TimeOfDay _endTime = const TimeOfDay(hour: 18, minute: 0);

  final bool _hasVotingLicense = true;

  final Map<String, bool> _friendDelegation = {
    'Sarah': true,
    'Liam': true,
    'Emma': false,
    'Noah': false,
  };

  final List<Map<String, dynamic>> _attachedDevices = [
    {
      'id': 'd1',
      'name': 'Living Room Soundbar',
      'type': 'Speaker',
      'allowedFriends': ['Sarah', 'Liam'],
      'permissionLevel': 'Full Control',
      'isActive': true,
    },
    {
      'id': 'd2',
      'name': 'Alex\'s iPhone 15 Pro',
      'type': 'Mobile',
      'allowedFriends': ['Sarah'],
      'permissionLevel': 'Queue Only',
      'isActive': true,
    },
    {
      'id': 'd3',
      'name': 'Studio Audio Display',
      'type': 'Tablet',
      'allowedFriends': <String>[],
      'permissionLevel': 'View Only',
      'isActive': false,
    },
  ];

  bool _isPlaylistPublicByDefault = true;

  String _playlistEditingRights = 'Everyone';

  final bool _hasPlaylistEditorLicense = true;

  final List<String> _invitedEditors = ['Sarah', 'Liam'];

  bool _strictIsolationEnforced = true;

  bool _encryptLocalData = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: const Text('Access & Permissions'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(settingsRoute);
            }
          },
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(icon: Icon(Icons.person_outline_rounded), text: 'Profile'),
            Tab(icon: Icon(Icons.how_to_vote_rounded), text: 'Track Voting'),
            Tab(icon: Icon(Icons.devices_rounded), text: 'Delegation'),
            Tab(
              icon: Icon(Icons.playlist_add_check_rounded),
              text: 'Playlist Editor',
            ),
            Tab(icon: Icon(Icons.security_rounded), text: 'Data Security'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildProfilePermissionsTab(colorScheme, textTheme),
          _buildVotingPermissionsTab(colorScheme, textTheme),
          _buildControlDelegationTab(colorScheme, textTheme),
          _buildPlaylistEditorTab(colorScheme, textTheme),
          _buildDataSecurityTab(colorScheme, textTheme),
        ],
      ),
    );
  }

  Widget _buildProfilePermissionsTab(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            'Public Information Visibility',
            'Define who can see your name, avatar, and public bio',
            Icons.visibility_rounded,
            colorScheme,
            textTheme,
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Public Info Access'),
                    subtitle: Text(
                      'Currently set to: $_publicInfoVisibility',
                    ),
                    trailing: DropdownButton<String>(
                      value: _publicInfoVisibility,
                      underline: const SizedBox(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _publicInfoVisibility = val;
                          });
                        }
                      },
                      items: ['Everyone', 'Friends Only', 'Only Me']
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader(
            'Friends-Only Information Restrictions',
            'Limit activity details strictly to verified friends',
            Icons.group_outlined,
            colorScheme,
            textTheme,
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Restrict Listening History'),
                  subtitle: const Text(
                    'Only friends can view your recent tracks',
                  ),
                  value: _restrictListeningHistoryToFriends,
                  onChanged: (val) {
                    setState(() {
                      _restrictListeningHistoryToFriends = val;
                    });
                  },
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                SwitchListTile(
                  title: const Text('Restrict Currently Playing Status'),
                  subtitle: const Text('Live activity visible to friends only'),
                  value: _restrictStatusToFriends,
                  onChanged: (val) {
                    setState(() {
                      _restrictStatusToFriends = val;
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader(
            'Private Information & Music Preferences',
            'Configure access to private personal data & taste profile',
            Icons.lock_outline_rounded,
            colorScheme,
            textTheme,
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Music Taste & Preferences'),
                    subtitle: const Text(
                      'Control visibility of genres and personal ratings',
                    ),
                    trailing: DropdownButton<String>(
                      value: _musicPreferencesVisibility,
                      underline: const SizedBox(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                          _musicPreferencesVisibility = val;
                          });
                        }
                      },
                      items: ['Public', 'Friends', 'Private']
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVotingPermissionsTab(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            'Event Visibility Management',
            'Control who can discover events and participate in voting',
            Icons.event_seat_rounded,
            colorScheme,
            textTheme,
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isEventPublic
                                  ? 'Public Event (Default)'
                                  : 'Private Event (Invited Only)',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _isEventPublic
                                  ? 'All users can find the event and vote on tracks.'
                                  : 'Only invited users can discover the event and vote.',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _isEventPublic,
                        onChanged: (val) {
                          setState(() {
                            _isEventPublic = val;
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: _buildSectionHeader(
                  'License Management',
                  'Restrict voting rights based on active event licenses',
                  Icons.card_membership_rounded,
                  colorScheme,
                  textTheme,
                ),
              ),
              const SizedBox(width: 12),
              Chip(
                avatar: Icon(
                  _hasVotingLicense
                      ? Icons.verified_rounded
                      : Icons.info_outline,
                  size: 16,
                  color: _hasVotingLicense
                      ? colorScheme.onPrimaryContainer
                      : colorScheme.onErrorContainer,
                ),
                label: Text(
                  _hasVotingLicense ? 'Pro License' : 'Standard',
                  style: textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                backgroundColor: _hasVotingLicense
                    ? colorScheme.primaryContainer
                    : colorScheme.errorContainer,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    _votingRightsMode == 'Open'
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: _votingRightsMode == 'Open'
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                  title: const Text('Open Voting (Default)'),
                  subtitle: const Text(
                    'Everyone is permitted to vote on tracks',
                  ),
                  onTap: () {
                    setState(() => _votingRightsMode = 'Open');
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    _votingRightsMode == 'Invited'
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: _votingRightsMode == 'Invited'
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                  title: const Text('Restricted to Invited Users'),
                  subtitle: const Text(
                    'Requires Pro License: Only invited guests can vote',
                  ),
                  onTap: _hasVotingLicense
                      ? () {
                          setState(() => _votingRightsMode = 'Invited');
                        }
                      : null,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    _votingRightsMode == 'TimeAndLocation'
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: _votingRightsMode == 'TimeAndLocation'
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                  title: const Text('Time & Location Restricted'),
                  subtitle: const Text(
                    'Requires Pro License: Restrict voting to specific place & time window',
                  ),
                  onTap: _hasVotingLicense
                      ? () {
                          setState(() => _votingRightsMode = 'TimeAndLocation');
                        }
                      : null,
                ),
                if (_votingRightsMode == 'TimeAndLocation') ...[
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Geofenced Radius',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Slider(
                            value: _geoRadiusMeters,
                            min: 100,
                            max: 2000,
                            divisions: 19,
                            label: '${_geoRadiusMeters.round()} meters',
                            onChanged: (val) {
                              setState(() {
                                _geoRadiusMeters = val;
                              });
                            },
                          ),
                          Text(
                            'Allowed distance: ${_geoRadiusMeters.round()} meters from venue',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Time Window Restriction',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    final picked = await showTimePicker(
                                      context: context,
                                      initialTime: _startTime,
                                    );
                                    if (picked != null) {
                                      setState(() => _startTime = picked);
                                    }
                                  },
                                  icon: const Icon(Icons.access_time_rounded),
                                  label: Text(
                                    'From: ${_startTime.format(context)}',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    final picked = await showTimePicker(
                                      context: context,
                                      initialTime: _endTime,
                                    );
                                    if (picked != null) {
                                      setState(() => _endTime = picked);
                                    }
                                  },
                                  icon: const Icon(Icons.access_time_rounded),
                                  label: Text(
                                    'To: ${_endTime.format(context)}',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlDelegationTab(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            'Friend Control Delegation',
            'Grant music control permissions to selected friends',
            Icons.people_outline_rounded,
            colorScheme,
            textTheme,
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: _friendDelegation.keys.map((friendName) {
                final isAllowed = _friendDelegation[friendName] ?? false;
                return SwitchListTile(
                  secondary: CircleAvatar(
                    radius: 18,
                    backgroundColor: colorScheme.primaryContainer,
                    child: Text(
                      friendName[0],
                      style: TextStyle(color: colorScheme.onPrimaryContainer),
                    ),
                  ),
                  title: Text(friendName),
                  subtitle: Text(
                    isAllowed
                        ? 'Allowed to control music'
                        : 'No control access',
                  ),
                  value: isAllowed,
                  onChanged: (val) {
                    setState(() {
                      _friendDelegation[friendName] = val;
                    });
                  },
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader(
            'Device-Specific Permissions',
            'Configure music control permissions per attached device on your account',
            Icons.speaker_group_rounded,
            colorScheme,
            textTheme,
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _attachedDevices.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final device = _attachedDevices[index];
              return Card(
                elevation: 0,
                color: colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            device['type'] == 'Speaker'
                                ? Icons.speaker_rounded
                                : device['type'] == 'Mobile'
                                ? Icons.smartphone_rounded
                                : Icons.tablet_rounded,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  device['name'] as String,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Attached Device • ${device['permissionLevel']}',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: device['isActive'] as bool,
                            onChanged: (val) {
                              setState(() {
                                device['isActive'] = val;
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Permission Level:',
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          DropdownButton<String>(
                            value: device['permissionLevel'] as String,
                            underline: const SizedBox(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  device['permissionLevel'] = val;
                                });
                              }
                            },
                            items: ['Full Control', 'Queue Only', 'View Only']
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPlaylistEditorTab(ColorScheme colorScheme, TextTheme textTheme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            'Playlist Visibility Management',
            'Set default access controls for created playlists',
            Icons.playlist_add_check_rounded,
            colorScheme,
            textTheme,
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Public Playlists by Default'),
                    subtitle: Text(
                      _isPlaylistPublicByDefault
                          ? 'Accessible by every user on the platform.'
                          : 'Private: Access restricted exclusively to invited users.',
                    ),
                    value: _isPlaylistPublicByDefault,
                    onChanged: (val) {
                      setState(() {
                        _isPlaylistPublicByDefault = val;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: _buildSectionHeader(
                  'License & Editing Rights',
                  'Manage editing permissions for playlist tracks',
                  Icons.edit_attributes_rounded,
                  colorScheme,
                  textTheme,
                ),
              ),
              const SizedBox(width: 12),
              Chip(
                avatar: Icon(
                  _hasPlaylistEditorLicense
                      ? Icons.star_rounded
                      : Icons.info_outline,
                  size: 16,
                  color: colorScheme.onPrimaryContainer,
                ),
                label: const Text('Editor License'),
                backgroundColor: colorScheme.primaryContainer,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    _playlistEditingRights == 'Everyone'
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: _playlistEditingRights == 'Everyone'
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                  title: const Text('Everyone Allowed to Edit (Default)'),
                  subtitle: const Text(
                    'Open collaborative editing for all visitors',
                  ),
                  onTap: () {
                    setState(() => _playlistEditingRights = 'Everyone');
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    _playlistEditingRights == 'InvitedOnly'
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: _playlistEditingRights == 'InvitedOnly'
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                  title: const Text('Restricted to Invited Users'),
                  subtitle: const Text(
                    'Requires License: Only explicitly invited users can modify tracks',
                  ),
                  onTap: _hasPlaylistEditorLicense
                      ? () {
                          setState(
                            () => _playlistEditingRights = 'InvitedOnly',
                          );
                        }
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader(
            'Invited Playlist Editors',
            'Explicitly authorized collaborators with editing rights',
            Icons.person_add_alt_1_rounded,
            colorScheme,
            textTheme,
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                ..._invitedEditors.map(
                  (editor) => ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colorScheme.secondaryContainer,
                      child: Text(editor[0]),
                    ),
                    title: Text(editor),
                    subtitle: const Text('Granted Edit Permission'),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.remove_circle_outline,
                        color: Colors.red,
                      ),
                      onPressed: () {
                        setState(() {
                          _invitedEditors.remove(editor);
                        });
                      },
                    ),
                  ),
                ),
                ListTile(
                  leading: Icon(
                    Icons.add_circle_outline_rounded,
                    color: colorScheme.primary,
                  ),
                  title: Text(
                    'Invite Collaborator',
                    style: TextStyle(color: colorScheme.primary),
                  ),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Collaborator invite dialog opened'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataSecurityTab(ColorScheme colorScheme, TextTheme textTheme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.shield_rounded,
                  size: 36,
                  color: colorScheme.onPrimaryContainer,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Data Security & Privacy Enforced',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Authenticated users are granted access to their own data, and strictly denied access to other users\' data.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader(
            'Data Access Enforcement Rules',
            'Current system access control status for your account',
            Icons.admin_panel_settings_rounded,
            colorScheme,
            textTheme,
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(
                    Icons.check_circle_rounded,
                    color: Colors.green,
                  ),
                  title: Text('Access to Own Data'),
                  subtitle: Text('Granted (Authenticated session verified)'),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                const ListTile(
                  leading: Icon(Icons.block_rounded, color: Colors.red),
                  title: Text('Access to Other Users\' Data'),
                  subtitle: Text('Strictly Denied (System-level isolation)'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader(
            'Security Policies & Session Management',
            'Additional account isolation and encryption controls',
            Icons.lock_reset_rounded,
            colorScheme,
            textTheme,
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Strict Data Isolation Enforcement'),
                  subtitle: const Text('Prevent cross-user token sharing'),
                  value: _strictIsolationEnforced,
                  onChanged: (val) {
                    setState(() {
                      _strictIsolationEnforced = val;
                    });
                  },
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                SwitchListTile(
                  title: const Text('Local Storage Encryption'),
                  subtitle: const Text(
                    'Encrypt cached credentials and preference tokens',
                  ),
                  value: _encryptLocalData,
                  onChanged: (val) {
                    setState(() {
                      _encryptLocalData = val;
                    });
                  },
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(
                    Icons.phonelink_erase_rounded,
                    color: Colors.orange,
                  ),
                  title: const Text('Revoke Other Active Sessions'),
                  subtitle: const Text('Log out all other attached devices'),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('All other sessions revoked.'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    String title,
    String subtitle,
    IconData icon,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: colorScheme.primary, size: 22),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                title,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

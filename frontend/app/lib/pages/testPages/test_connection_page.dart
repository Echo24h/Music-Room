// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:provider/provider.dart';

// import 'package:app/core/network/app_network.dart';
// import 'package:app/core/controllers/repository_controller.dart';
// import 'package:app/core/controllers/selection_controllers.dart';
// import 'package:app/core/models/song/song.dart';
// import 'package:app/features/music/song/data/song_repository.dart';

// // Import your stores and widgets here
// import 'package:app/features/music/song/presentation/stores/song_list_store.dart';
// import 'package:app/features/music/song/presentation/stores/song_detail_store.dart';
// import 'package:app/features/music/song/presentation/widgets/song_list_widget.dart';
// import 'package:app/features/music/song/presentation/widgets/song_detail_widget.dart';

// class TestConnectionPage extends StatefulWidget {
//   const TestConnectionPage({super.key});

//   @override
//   State<TestConnectionPage> createState() => _TestConnectionPageState();
// }

// class _TestConnectionPageState extends State<TestConnectionPage> {
//   late final RepositoryController<SongRepository> _repoController;
//   late final SelectionController<String, Song> _selectionController;
  
//   late final SongListStore _listStore;
//   late final SongDetailStore _detailStore;

//   bool _isInitialized = false;

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
    
//     // Ensure stores are only initialized once when the dependencies resolve
//     if (!_isInitialized) {
//       // 1. Obtain the network dependency (Assuming Provider is used)
//       final appNetwork = context.read<AppNetwork>();
      
//       // 2. Create the Repository and shared Controllers
//       final repository = SongRepository.create(appNetwork);
//       _repoController = RepositoryController<SongRepository>(repository: repository);
//       _selectionController = SelectionController<String, Song>(initialID: null);

//       // 3. Initialize Stores
//       _listStore = SongListStore(
//         selection: _selectionController,
//         repository: _repoController,
//       );
      
//       _detailStore = SongDetailStore(
//         repository: _repoController,
//       );

//       // 4. Start listening to network streams
//       _listStore.start();
//       _detailStore.start();
      
//       _isInitialized = true;
//     }
//   }

//   @override
//   void dispose() {
//     // Both stores attempt to dispose the same shared RepositoryController in their stop() methods.
//     // Ensure you handle shared disposal safely in your store architecture.
//     _listStore.stop();
//     _detailStore.stop();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_rounded),
//           onPressed: () {
//             if (context.canPop()) {
//               context.pop();
//             } else {
//               // Fallback routing if there is no previous stack history
//               context.go('/home-page'); 
//             }
//           },
//         ),
//         title: const Text('Test Connection'),
//         centerTitle: true,
//       ),
//       body: Column(
//         children: [
//           // Top Half: Song Detail Player
//           Expanded(
//             flex: 1,
//             child: Container(
//               color: Theme.of(context).colorScheme.surface,
//               child: SongDetailWidget(
//                 store: _detailStore,
//                 onPlayToggle: () {
//                   _detailStore.playSong();
//                 },
//                 onLikeToggle: () {
//                   // ScaffoldMessenger.of(context).showSnackBar(
//                   //   const SnackBar(content: Text('Like toggled')),
//                   // );
//                 },
//               ),
//             ),
//           ),
          
//           const Divider(height: 1, thickness: 1),
          
//           // Bottom Half: Song List
//           Expanded(
//             flex: 1,
//             child: Container(
//               color: Theme.of(context).colorScheme.surfaceContainerLow,
//               child: SongListWidget(
//                 store: _listStore,
//                 onSongTap: (song) {
//                   // Trigger detail update when a song is tapped
//                   debugPrint('Tapped on song: ${song.title}');
//                 },
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
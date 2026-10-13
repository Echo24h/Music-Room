// Public Hydration Library Barrel File
//
// Exposes strictly the public API facade: the [Hydration] wrapper, its 5 scenario contexts,
// and supporting annotations and schema enums.
// Internal subsystem implementations are restricted from outside access.

export 'src/annotations/hydration_annotation.dart';

export 'src/models/hydration.models.dart'
    show HydrationDrainBudget, PatchEnvelope;

export 'src/contracts/_contracts.dart'
    show
        IHydrationDatabase,
        HydrationQueueRecord,
        IAssetHydrationDao,
        IAssetStorageRepository,
        IAssetDownloadCoordinator,
        IAssetEventListener,
        AssetUpdateNotification,
        DeletionPredicate,
        PatchApiClient,
        ScreenHydrationRegistry,
        HydrationLogger,
        HydrationLogLevel;

export 'src/adapters/chihuahua_patch_adapter.dart'
    show ChihuahuaPatchAdapter;

export 'src/core/foreground/hydration_observer_nav.dart'
    show HydrationNavigatorObserver, HasEntityId;

export 'src/wrapper/hydration.dart'
    show
        Hydration,
        HydrationBootstrap,
        HydrationMedia,
        HydrationMaintenance,
        HydrationLifecycle,
        HydrationFastPath;

export 'src/widgets/hydrated_image.dart' show HydratedImage;
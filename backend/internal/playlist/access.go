package playlist

import (
	db "example.com/music-app/db/sqlc"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// canViewPlaylist implémente la visibilité (V.2.3) : une playlist publique
// se trouve et se lit par tout le monde ; une privée seulement par son
// propriétaire ou un membre invité (playlist_members).
func canViewPlaylist(playlist db.Playlist, viewerRole db.NullMemberRole, viewerID int64) bool {
	if playlist.Visibility == db.ResourceVisibilityPublic || playlist.OwnerID == viewerID {
		return true
	}
	return viewerRole.Valid
}

// canEditPlaylist implémente la licence d'édition (V.2.3) : par défaut tout
// le monde peut éditer (dès lors qu'il peut voir la playlist) ;
// "invited_only" restreint l'édition aux membres invités.
func canEditPlaylist(playlist db.Playlist, viewerRole db.NullMemberRole, viewerID int64) bool {
	if playlist.OwnerID == viewerID {
		return true
	}
	if playlist.EditLicense == db.EditLicenseInvitedOnly {
		return viewerRole.Valid
	}
	return canViewPlaylist(playlist, viewerRole, viewerID)
}

func validEditLicense(value string) (string, error) {
	if value == "" {
		return "everyone", nil
	}
	if value != "everyone" && value != "invited_only" {
		return "", status.Error(codes.InvalidArgument, "edit_license must be everyone or invited_only")
	}
	return value, nil
}

// coverExtensions/maxCoverBytes/validCoverUpload mirror
// internal/user/access.go's avatar validation -- same formats, same limit.
// Kept separate rather than shared: two call sites don't justify a package
// just for this, and each service already owns its own small validators
// (validEditLicense right above, for instance).
var coverExtensions = map[string]string{
	"image/png":  "png",
	"image/jpeg": "jpg",
	"image/webp": "webp",
}

const maxCoverBytes = 5 << 20 // 5 Mio

func validCoverUpload(contentType string, data []byte) (ext string, err error) {
	ext, ok := coverExtensions[contentType]
	if !ok {
		return "", status.Error(codes.InvalidArgument, "content_type must be image/png, image/jpeg or image/webp")
	}
	if len(data) == 0 {
		return "", status.Error(codes.InvalidArgument, "image_data is required")
	}
	if len(data) > maxCoverBytes {
		return "", status.Error(codes.InvalidArgument, "image must be smaller than 5MB")
	}
	return ext, nil
}

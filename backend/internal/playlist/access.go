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

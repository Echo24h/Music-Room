# `MusicProviderService` — catalogue Deezer

Support technique partagé (recherche + cache de morceaux), pas un des 3
services du sujet en soi — utilisé par `PlaylistService.AddSongToPlaylist`
et `EventService.SuggestSong` pour résoudre un `deezer_song_id` en morceau
local persisté. Implémenté dans `internal/music_provider/` ; le client HTTP
vers l'API publique de Deezer est `deezer_client.go`.

Les deux RPC exigent un token de session (`authorization: Bearer <token>`),
sans quoi c'est `Unauthenticated` (401) — l'authentification est la seule
règle ici : le catalogue Deezer n'a pas de notion de propriétaire ou de
visibilité, aucun objet `*_public_id` n'est en jeu
([`docs/permissions.md`](../permissions.md) §6 : pas de type `song` dans le
modèle, déjà lisible par tout compte connecté).

| RPC | REST | But |
| --- | --- | --- |
| [`GetSong`](#getsong) | `GET /v1/songs/{id}` | Un morceau, par son id **Deezer** |
| [`SearchSongs`](#searchsongs) | `GET /v1/songs/search` | Recherche plein texte sur Deezer |

## Types

### `SongDTO`

| Champ | Type | Description |
| --- | --- | --- |
| `id` | `string` *(int64)* | Id interne (`songs.id`, notre cache). `-1` pour un résultat de `SearchSongs` : rien n'est persisté à la recherche, seulement au moment où `AddSongToPlaylist`/`SuggestSong` l'ajoutent réellement quelque part. |
| `deezer_song_id` | `string` *(int64)* | Id chez Deezer — c'est **cet** id qu'on utilise partout ailleurs dans l'API (`AddSongToPlaylistRequest.deezer_song_id`, etc.), jamais `id`. |
| `title` | `string` | |
| `duration_seconds` | `string` *(int64)* | Toujours `30` pour un résultat direct de Deezer (l'API publique ne renvoie qu'un extrait de 30s) ; la vraie durée n'est connue qu'après mise en cache locale (`songs.duration_seconds`, rempli différemment par `internal/songs`). |
| `artist_name` | `string` | |
| `deezer_artist_id` | `string` *(int64)* | |
| `album_title` | `string` | |
| `deezer_album_id` | `string` *(int64)* | |
| `cover_url` | `string` | Pochette : `cover_medium`, ou `cover_big` si absente. |
| `preview_url` | `string` | Extrait audio 30s hébergé par Deezer. |

---

## `GetSong`

**Interroge l'API Deezer en direct** (`GET https://api.deezer.com/track/{id}`),
pas le cache local `songs` — malgré le nom REST `/v1/songs/{id}`, `id` est
l'id **Deezer** du morceau, pas `songs.id`.

**Request** (`GetSongRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `id` | `string` (partie de l'URL) | Id Deezer du morceau, sous forme de chaîne côté proto (pas `int64` comme partout ailleurs — incohérence mineure avec le reste de l'API). |

**Response** (`GetSongResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `song` | `SongDTO` | `id` vaut `-1` (voir ci-dessus : rien n'est mis en cache par cette RPC). |

**Erreurs**

| Code | Quand |
| --- | --- |
| `Internal` | `id` vide, ou Deezer renvoie une erreur (morceau inconnu, quota API...) — `internal/music_provider/deezer_client.go` remonte l'erreur brute plutôt que de la traduire en code gRPC précis. |

---

## `SearchSongs`

Recherche plein texte côté Deezer (`GET https://api.deezer.com/search?q=`),
sans mise en cache : la persistance dans `songs` arrive plus tard, quand un
résultat est effectivement ajouté à une playlist ou une file de vote.

**Request** (`SearchSongsRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `query` | `string` (`?query=` côté REST) | Requête libre. Vide → réponse vide immédiate, pas d'appel à Deezer. |

**Response** (`SearchSongsResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `songs` | `SongDTO[]` | Chaque `id` vaut `-1` (voir `SongDTO`). |

**Erreurs**

| Code | Quand |
| --- | --- |
| `Internal` | Deezer renvoie une erreur. |

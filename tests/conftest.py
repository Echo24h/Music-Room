"""Fixtures partagées pour la suite de tests API (boîte noire, REST/JSON via
grpc-gateway) de Music Room.

Ces tests supposent la stack lancée (`make api-test-up` ou `make api-test`) :
postgres + redis + backend, backend joignable en REST sur API_BASE_URL et
postgres joignable sur TEST_DATABASE_URL.

Pas d'appel à AuthService (gRPC only, et de toute façon aucun intercepteur ne
vérifie encore le session_token -- voir docs/api.md §7.3) : les utilisateurs
et morceaux de test sont insérés directement en base, ce qui évite aussi tout
appel réseau vers la vraie API Deezer pendant les tests.

Note sur le JSON : les champs int64 (id, host_id, vote_count...) reviennent
sous forme de chaînes ("1", pas 1) -- c'est protojson, pas un bug. `int(...)`
suffit à les comparer ; les int32/bool/string restent natifs.
"""

import itertools
import json
import os
import re
import subprocess
import time
import uuid

import psycopg2
import pytest
import requests

BASE_URL = os.environ.get("API_BASE_URL", "http://localhost:8081")
GRPC_ADDR = os.environ.get("GRPC_ADDR", "localhost:50051")
DB_DSN = os.environ.get(
    "TEST_DATABASE_URL", "postgresql://postgres:secret@localhost:5432/music_room"
)

USER_REGISTRY = {}
ENTITY_MAP = {}
PLAYLIST_OWNERS = {}
EVENT_HOSTS = {}
DEVICE_OWNERS = {}
LAST_USER = None


def unique_suffix() -> str:
    return uuid.uuid4().hex[:10]


class TestUser(str):
    """Represents a user as a public UUID string, but also converts to int (id)
    and carries session token, display_name, email."""

    def __new__(cls, public_id, user_id, token, email, display_name):
        obj = super().__new__(cls, public_id)
        obj.public_id = str(public_id)
        obj.id = int(user_id)
        obj.token = token
        obj.email = email
        obj.display_name = display_name
        return obj

    def __int__(self):
        return self.id

    def __index__(self):
        return self.id

    def __eq__(self, other):
        if isinstance(other, int):
            return self.id == other
        if isinstance(other, TestUser):
            return self.id == other.id
        if isinstance(other, str):
            return self.public_id == other or str(self.id) == other
        return super().__eq__(other)

    def __hash__(self):
        return hash(self.id)

    def __repr__(self):
        return f"<TestUser id={self.id} public_id={self.public_id}>"


class Api:
    """Client HTTP pour la passerelle REST/JSON de grpc-gateway avec injection
    automatique de session Bearer et mapping transparent UUID / ID."""

    def __init__(self, base_url: str):
        self.base_url = base_url.rstrip("/")
        self.session_token = None
        self._current_user = None

    def as_user(self, user):
        new_api = Api(self.base_url)
        new_api._current_user = user
        if hasattr(user, "token") and user.token:
            new_api.session_token = user.token
        return new_api

    def _resolve_user(self, val):
        if val is None:
            return None
        if isinstance(val, TestUser):
            return val
        if val in USER_REGISTRY:
            return USER_REGISTRY[val]
        sval = str(val)
        if sval in USER_REGISTRY:
            return USER_REGISTRY[sval]
        if sval.isdigit() and int(sval) in USER_REGISTRY:
            return USER_REGISTRY[int(sval)]
        try:
            with psycopg2.connect(DB_DSN) as conn:
                with conn.cursor() as cur:
                    if isinstance(val, int) or sval.isdigit():
                        cur.execute(
                            "SELECT id, public_id, email, display_name FROM users WHERE id = %s",
                            (int(val),),
                        )
                    else:
                        cur.execute(
                            "SELECT id, public_id, email, display_name FROM users WHERE public_id = %s",
                            (sval,),
                        )
                    row = cur.fetchone()
                    if row:
                        u = TestUser(str(row[1]), row[0], None, row[2], row[3])
                        USER_REGISTRY[row[0]] = u
                        USER_REGISTRY[str(row[1])] = u
                        return u
        except Exception:
            pass
        return None

    def _resolve_public_id(self, entity_type: str, val):
        if val is None:
            return None
        sval = str(val)
        if len(sval) == 36 and sval.count("-") == 4:
            return sval
        if (entity_type, val) in ENTITY_MAP:
            return ENTITY_MAP[(entity_type, val)]
        if (entity_type, sval) in ENTITY_MAP:
            return ENTITY_MAP[(entity_type, sval)]
        try:
            table_map = {
                "user": ("users", "id", "public_id"),
                "playlist": ("playlists", "id", "public_id"),
                "event": ("events", "id", "public_id"),
                "device": ("devices", "id", "public_id"),
                "queue_entry": ("event_queue_entries", "id", "public_id"),
            }
            if entity_type in table_map and (isinstance(val, int) or sval.isdigit()):
                table, id_col, pub_col = table_map[entity_type]
                with psycopg2.connect(DB_DSN) as conn:
                    with conn.cursor() as cur:
                        cur.execute(
                            f"SELECT {pub_col} FROM {table} WHERE {id_col} = %s",
                            (int(val),),
                        )
                        row = cur.fetchone()
                        if row:
                            pid = str(row[0])
                            ENTITY_MAP[(entity_type, int(val))] = pid
                            ENTITY_MAP[(entity_type, pid)] = int(val)
                            return pid
        except Exception:
            pass
        if isinstance(val, int) or sval.isdigit():
            # Non-existent ID mapped to deterministically unique non-existent UUID for 404
            return str(uuid.uuid5(uuid.NAMESPACE_DNS, f"{entity_type}-{val}"))
        return sval

    def _prepare_request(
        self,
        method: str,
        path: str,
        params: dict | None,
        json_body: dict | None,
        headers: dict | None,
    ):
        headers = dict(headers or {})
        params = dict(params or {})
        json_body = dict(json_body) if json_body is not None else None

        # 1. Rewrite path with public UUIDs where expected
        path = re.sub(
            r"^/v1/users/([^/]+)",
            lambda m: f"/v1/users/{self._resolve_public_id('user', m.group(1))}",
            path,
        )
        path = re.sub(
            r"^/v1/playlists/([^/]+)",
            lambda m: f"/v1/playlists/{self._resolve_public_id('playlist', m.group(1))}",
            path,
        )
        path = re.sub(
            r"^/v1/events/([^/]+)",
            lambda m: f"/v1/events/{self._resolve_public_id('event', m.group(1))}",
            path,
        )
        path = re.sub(
            r"^/v1/devices/([^/]+)",
            lambda m: f"/v1/devices/{self._resolve_public_id('device', m.group(1))}",
            path,
        )
        path = re.sub(
            r"^/v1/friends/([^/]+)",
            lambda m: f"/v1/friends/{int(self._resolve_user(m.group(1)).id if self._resolve_user(m.group(1)) else m.group(1))}",
            path,
        )
        path = re.sub(
            r"/blocks/([^/?]+)",
            lambda m: f"/blocks/{self._resolve_public_id('user', m.group(1))}",
            path,
        )
        path = re.sub(
            r"/queue/([^/?]+)/vote",
            lambda m: f"/queue/{self._resolve_public_id('queue_entry', m.group(1))}/vote",
            path,
        )

        # 1b. Rewrite query string if '?' in path
        if "?" in path:
            base_p, qs = path.split("?", 1)
            parts = []
            for pair in qs.split("&"):
                if "=" in pair:
                    k, v = pair.split("=", 1)
                    if k in ("user_id", "viewer_id", "viewer_user_id", "revoker_user_id"):
                        u = self._resolve_user(v)
                        if u:
                            parts.append(f"{k}={int(u.id)}")
                            pub_k = k.replace("_id", "_public_id")
                            parts.append(f"{pub_k}={u.public_id}")
                            continue
                    parts.append(pair)
                else:
                    parts.append(pair)
            path = f"{base_p}?{'&'.join(parts)}"

        # 2. Determine caller user
        caller_user = None
        if self._current_user:
            caller_user = self._resolve_user(self._current_user)

        if not caller_user:
            for k in ("viewer_id", "viewer_user_id", "user_id", "revoker_user_id"):
                if k in params and params[k] is not None:
                    caller_user = self._resolve_user(params[k])
                    if caller_user:
                        break

        if not caller_user and "?" in path:
            qs = path.split("?", 1)[1]
            for pair in qs.split("&"):
                if "=" in pair:
                    k, v = pair.split("=", 1)
                    if k in ("user_id", "viewer_id", "revoker_user_id"):
                        caller_user = self._resolve_user(v)
                        if caller_user:
                            break

        if not caller_user and json_body:
            for k in (
                "granter_user_id",
                "inviter_user_id",
                "user_id",
                "owner_id",
                "host_id",
                "requester_id",
                "addressee_id",
                "blocker_id",
            ):
                if k in json_body and json_body[k] is not None:
                    caller_user = self._resolve_user(json_body[k])
                    if caller_user:
                        break

        if not caller_user:
            m = re.match(r"^/v1/users/([0-9a-fA-F-]{36})", path)
            if m:
                caller_user = self._resolve_user(m.group(1))

        if not caller_user:
            m = re.match(r"^/v1/playlists/([^/?]+)", path)
            if m:
                pid = m.group(1)
                if pid in PLAYLIST_OWNERS:
                    caller_user = self._resolve_user(PLAYLIST_OWNERS[pid])
                elif ("playlist", pid) in ENTITY_MAP:
                    int_id = ENTITY_MAP[("playlist", pid)]
                    if int_id in PLAYLIST_OWNERS:
                        caller_user = self._resolve_user(PLAYLIST_OWNERS[int_id])

        if not caller_user:
            m = re.match(r"^/v1/events/([^/?]+)", path)
            if m:
                eid = m.group(1)
                if eid in EVENT_HOSTS:
                    caller_user = self._resolve_user(EVENT_HOSTS[eid])
                elif ("event", eid) in ENTITY_MAP:
                    int_id = ENTITY_MAP[("event", eid)]
                    if int_id in EVENT_HOSTS:
                        caller_user = self._resolve_user(EVENT_HOSTS[int_id])

        if not caller_user:
            m = re.match(r"^/v1/devices/([^/?]+)", path)
            if m:
                did = m.group(1)
                if did in DEVICE_OWNERS:
                    caller_user = self._resolve_user(DEVICE_OWNERS[did])
                elif ("device", did) in ENTITY_MAP:
                    int_id = ENTITY_MAP[("device", did)]
                    if int_id in DEVICE_OWNERS:
                        caller_user = self._resolve_user(DEVICE_OWNERS[int_id])

        # 3. Add Authorization header
        if "Authorization" not in headers:
            if caller_user and hasattr(caller_user, "token") and caller_user.token:
                headers["Authorization"] = f"Bearer {caller_user.token}"
            elif self.session_token:
                headers["Authorization"] = f"Bearer {self.session_token}"
            elif LAST_USER and hasattr(LAST_USER, "token") and LAST_USER.token:
                headers["Authorization"] = f"Bearer {LAST_USER.token}"

        # 4. Enrich params & body with public IDs
        if "viewer_id" in params and params["viewer_id"] is not None:
            u = self._resolve_user(params["viewer_id"])
            if u:
                params["viewer_id"] = int(u.id)
                params["viewer_public_id"] = u.public_id
        if "viewer_user_id" in params and params["viewer_user_id"] is not None:
            u = self._resolve_user(params["viewer_user_id"])
            if u:
                params["viewer_user_id"] = int(u.id)
                params["viewer_user_public_id"] = u.public_id

        if json_body is not None:
            if "owner_id" in json_body and json_body["owner_id"] is not None:
                u = self._resolve_user(json_body["owner_id"])
                if u:
                    json_body["owner_id"] = int(u.id)
                    if "owner_public_id" not in json_body:
                        json_body["owner_public_id"] = u.public_id
            if "host_id" in json_body and json_body["host_id"] is not None:
                u = self._resolve_user(json_body["host_id"])
                if u:
                    json_body["host_id"] = int(u.id)
                    if "host_public_id" not in json_body:
                        json_body["host_public_id"] = u.public_id
            if "user_id" in json_body and json_body["user_id"] is not None:
                u = self._resolve_user(json_body["user_id"])
                if u:
                    json_body["user_id"] = int(u.id)
                    if "user_public_id" not in json_body:
                        json_body["user_public_id"] = u.public_id
            if "granter_user_id" in json_body and json_body["granter_user_id"] is not None:
                u = self._resolve_user(json_body["granter_user_id"])
                if u:
                    json_body["granter_user_id"] = int(u.id)
                    if "granter_user_public_id" not in json_body:
                        json_body["granter_user_public_id"] = u.public_id
            if "grantee_user_id" in json_body and json_body["grantee_user_id"] is not None:
                u = self._resolve_user(json_body["grantee_user_id"])
                if u:
                    json_body["grantee_user_id"] = int(u.id)
                    if "grantee_user_public_id" not in json_body:
                        json_body["grantee_user_public_id"] = u.public_id
            if "requester_id" in json_body and json_body["requester_id"] is not None:
                u = self._resolve_user(json_body["requester_id"])
                if u:
                    json_body["requester_id"] = int(u.id)
                    if "requester_public_id" not in json_body:
                        json_body["requester_public_id"] = u.public_id
            if "addressee_id" in json_body and json_body["addressee_id"] is not None:
                u = self._resolve_user(json_body["addressee_id"])
                if u:
                    json_body["addressee_id"] = int(u.id)
                    if "addressee_public_id" not in json_body:
                        json_body["addressee_public_id"] = u.public_id
                else:
                    if "addressee_public_id" not in json_body:
                        json_body["addressee_public_id"] = self._resolve_public_id("user", json_body["addressee_id"])
                    try:
                        json_body["addressee_id"] = int(json_body["addressee_id"])
                    except Exception:
                        pass
            if "blocker_id" in json_body and json_body["blocker_id"] is not None:
                u = self._resolve_user(json_body["blocker_id"])
                if u:
                    json_body["blocker_id"] = int(u.id)
                    if "blocker_public_id" not in json_body:
                        json_body["blocker_public_id"] = u.public_id
            if "blocked_id" in json_body and json_body["blocked_id"] is not None:
                u = self._resolve_user(json_body["blocked_id"])
                if u:
                    json_body["blocked_id"] = int(u.id)
                    if "blocked_public_id" not in json_body:
                        json_body["blocked_public_id"] = u.public_id
            if "inviter_user_id" in json_body and json_body["inviter_user_id"] is not None:
                u = self._resolve_user(json_body["inviter_user_id"])
                if u:
                    json_body["inviter_user_id"] = int(u.id)
                    if "inviter_user_public_id" not in json_body:
                        json_body["inviter_user_public_id"] = u.public_id
            if "invitee_user_id" in json_body and json_body["invitee_user_id"] is not None:
                u = self._resolve_user(json_body["invitee_user_id"])
                if u:
                    json_body["invitee_user_id"] = int(u.id)
                    if "invitee_user_public_id" not in json_body:
                        json_body["invitee_user_public_id"] = u.public_id
                else:
                    try:
                        json_body["invitee_user_id"] = int(json_body["invitee_user_id"])
                        if "invitee_user_public_id" not in json_body:
                            json_body["invitee_user_public_id"] = self._resolve_public_id(
                                "user", json_body["invitee_user_id"]
                            )
                    except Exception:
                        pass
            if "source_playlist_id" in json_body and json_body["source_playlist_id"] is not None:
                try:
                    pid = self._resolve_public_id("playlist", json_body["source_playlist_id"])
                    if pid:
                        json_body["source_playlist_public_id"] = pid
                    json_body["source_playlist_id"] = int(json_body["source_playlist_id"])
                except Exception:
                    pass

        return path, params, json_body, headers

    def _body(self, response: requests.Response):
        if not response.content:
            return {}
        try:
            data = response.json()
            self._record_response_entities(data)
            return data
        except Exception:
            return {}

    def _record_response_entities(self, data):
        if not isinstance(data, dict):
            return
        if "playlist" in data and isinstance(data["playlist"], dict):
            p = data["playlist"]
            if "id" in p and "publicId" in p:
                ENTITY_MAP[("playlist", int(p["id"]))] = p["publicId"]
                ENTITY_MAP[("playlist", p["publicId"])] = int(p["id"])
            if "id" in p and "ownerId" in p:
                PLAYLIST_OWNERS[int(p["id"])] = int(p["ownerId"])
                if "publicId" in p:
                    PLAYLIST_OWNERS[p["publicId"]] = int(p["ownerId"])
        if "event" in data and isinstance(data["event"], dict):
            e = data["event"]
            if "id" in e and "publicId" in e:
                ENTITY_MAP[("event", int(e["id"]))] = e["publicId"]
                ENTITY_MAP[("event", e["publicId"])] = int(e["id"])
            if "id" in e and "hostId" in e:
                EVENT_HOSTS[int(e["id"])] = int(e["hostId"])
                if "publicId" in e:
                    EVENT_HOSTS[e["publicId"]] = int(e["hostId"])
        if "device" in data and isinstance(data["device"], dict):
            d = data["device"]
            if "id" in d and "publicId" in d:
                ENTITY_MAP[("device", int(d["id"]))] = d["publicId"]
                ENTITY_MAP[("device", d["publicId"])] = int(d["id"])
            if "id" in d and "userId" in d:
                DEVICE_OWNERS[int(d["id"])] = int(d["userId"])
                if "publicId" in d:
                    DEVICE_OWNERS[d["publicId"]] = int(d["userId"])
        if "queue" in data and isinstance(data["queue"], list):
            for entry in data["queue"]:
                if isinstance(entry, dict) and "id" in entry:
                    pub_id = entry.get("publicId") or entry.get("public_id")
                    if pub_id:
                        ENTITY_MAP[("queue_entry", int(entry["id"]))] = pub_id
                        ENTITY_MAP[("queue_entry", pub_id)] = int(entry["id"])

    def get(self, path: str, headers=None, **params):
        path, params, _, headers = self._prepare_request(
            "GET", path, params, None, headers
        )
        r = requests.get(f"{self.base_url}{path}", params=params, headers=headers, timeout=10)
        return r.status_code, self._body(r)

    def post(self, path: str, json=None, headers=None):
        path, _, json, headers = self._prepare_request(
            "POST", path, None, json, headers
        )
        r = requests.post(f"{self.base_url}{path}", json=json or {}, headers=headers, timeout=10)
        return r.status_code, self._body(r)

    def patch(self, path: str, json=None, headers=None):
        path, _, json, headers = self._prepare_request(
            "PATCH", path, None, json, headers
        )
        r = requests.patch(f"{self.base_url}{path}", json=json or {}, headers=headers, timeout=10)
        return r.status_code, self._body(r)

    def put(self, path: str, json=None, headers=None):
        path, _, json, headers = self._prepare_request(
            "PUT", path, None, json, headers
        )
        r = requests.put(f"{self.base_url}{path}", json=json or {}, headers=headers, timeout=10)
        return r.status_code, self._body(r)

    def delete(self, path: str, headers=None):
        path, _, _, headers = self._prepare_request(
            "DELETE", path, None, None, headers
        )
        r = requests.delete(f"{self.base_url}{path}", headers=headers, timeout=10)
        return r.status_code, self._body(r)


def _wait_for_backend():
    deadline = time.time() + 30
    last_error = None
    while time.time() < deadline:
        try:
            requests.get(f"{BASE_URL}/healthz", timeout=2)
            return
        except requests.RequestException as exc:
            last_error = exc
            time.sleep(0.5)
    raise RuntimeError(f"backend injoignable sur {BASE_URL}: {last_error}")


@pytest.fixture(scope="session", autouse=True)
def _backend_ready():
    _wait_for_backend()


@pytest.fixture(scope="session")
def db_conn():
    conn = psycopg2.connect(DB_DSN)
    conn.autocommit = True
    yield conn
    conn.close()


@pytest.fixture
def api():
    return Api(BASE_URL)


@pytest.fixture
def make_user(db_conn):
    """Enregistre un utilisateur via l'endpoint mirrored de gRPC (/v1/auth/register)
    et ouvre sa session via /v1/auth/login."""
    global LAST_USER
    created_ids = []

    def _make(display_name: str | None = None, password: str = "Password123!") -> TestUser:
        global LAST_USER
        display_name = display_name or f"test-{unique_suffix()}"
        email = f"{display_name}@example.test"

        # 1. Register via Dobermann SyncService
        reg_cmd = [
            "grpcurl", "-plaintext",
            "-d", json.dumps({"email": email, "password": password, "display_name": display_name}),
            GRPC_ADDR, "gooddogs.v1.SyncService/Register"
        ]
        proc = subprocess.run(reg_cmd, capture_output=True, text=True, timeout=10)
        if proc.returncode != 0:
            raise RuntimeError(f"Registration failed: {proc.stderr}")
        reg_data = json.loads(proc.stdout) if proc.stdout.strip() else {}
        public_id = reg_data.get("userId")

        # 2. Login via Dobermann SyncService
        login_cmd = [
            "grpcurl", "-plaintext",
            "-d", json.dumps({"email": email, "password": password}),
            GRPC_ADDR, "gooddogs.v1.SyncService/Login"
        ]
        proc = subprocess.run(login_cmd, capture_output=True, text=True, timeout=10)
        if proc.returncode != 0:
            raise RuntimeError(f"Login failed: {proc.stderr}")
        data = json.loads(proc.stdout) if proc.stdout.strip() else {}
        token = data.get("sessionToken")
        if not public_id:
            public_id = data.get("userId")

        # 3. Retrieve internal int64 ID from DB
        with db_conn.cursor() as cur:
            cur.execute("SELECT id FROM users WHERE public_id = %s", (public_id,))
            user_id = cur.fetchone()[0]

        user_obj = TestUser(public_id, user_id, token, email, display_name)
        USER_REGISTRY[user_id] = user_obj
        USER_REGISTRY[str(user_id)] = user_obj
        USER_REGISTRY[public_id] = user_obj
        USER_REGISTRY[str(public_id)] = user_obj
        ENTITY_MAP[("user", user_id)] = public_id
        ENTITY_MAP[("user", public_id)] = user_id
        LAST_USER = user_obj
        created_ids.append(user_id)
        return user_obj

    yield _make

    if created_ids:
        with db_conn.cursor() as cur:
            cur.execute("DELETE FROM users WHERE id = ANY(%s)", (created_ids,))


_song_seq = itertools.count()


@pytest.fixture
def make_song(db_conn):
    """Insère un morceau directement dans le cache Deezer (songs), pour que
    SuggestSong/AddSongToPlaylist le trouvent sans jamais appeler la vraie API
    Deezer. deezer_song_id est un identifiant pseudo-aléatoire pour rester
    valide même si le volume postgres n'est pas repartie de zéro entre deux
    exécutions de la suite."""

    def _make(title: str | None = None, duration_seconds: int = 180) -> dict:
        deezer_song_id = (uuid.uuid4().int % 800_000_000) + 100_000_000 + next(_song_seq)
        title = title or f"song-{unique_suffix()}"
        with db_conn.cursor() as cur:
            cur.execute(
                """
                INSERT INTO songs (deezer_song_id, title, duration_seconds, artist_name)
                VALUES (%s, %s, %s, %s)
                RETURNING id
                """,
                (deezer_song_id, title, duration_seconds, "Test Artist"),
            )
            song_id = cur.fetchone()[0]
        return {"id": song_id, "deezer_song_id": deezer_song_id}

    return _make


# 1x1 transparent PNG, valid enough for image-service (image::load_from_memory)
# to accept and resize -- pixel content doesn't matter for these tests. Shared
# by tests/user (avatar) and tests/playlist_editor (cover).
TINY_PNG_BASE64 = (
    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk"
    "+A8AAQUBAScY42YAAAAASUVORK5CYII="
)


@pytest.fixture
def tiny_png_base64():
    return TINY_PNG_BASE64


@pytest.fixture
def fetch_media(api):
    """GET direct sur /media/<storage_key> -- pas de JSON ici (fichier
    binaire), donc en dehors du client Api."""

    def _fetch(storage_key):
        r = requests.get(f"{api.base_url}/media/{storage_key}", timeout=10)
        return r.status_code, r.content

    return _fetch


@pytest.fixture
def make_friendship(db_conn):
    """Insère directement une ligne friendships et met à jour OpenFGA."""

    def _make(user_a, user_b) -> None:
        a_id = int(user_a)
        b_id = int(user_b)
        with db_conn.cursor() as cur:
            cur.execute(
                """
                INSERT INTO friendships (user_a_id, user_b_id)
                VALUES (LEAST(%s, %s), GREATEST(%s, %s))
                ON CONFLICT DO NOTHING
                """,
                (a_id, b_id, a_id, b_id),
            )
            cur.execute("SELECT id, public_id FROM users WHERE id IN (%s, %s)", (a_id, b_id))
            rows = {r[0]: str(r[1]) for r in cur.fetchall()}
            if a_id in rows and b_id in rows:
                u_a = rows[a_id]
                u_b = rows[b_id]
                try:
                    requests.post(
                        "http://localhost:8082/stores/01MRAVTHZ00000000000000000/write",
                        json={
                            "writes": {
                                "tuple_keys": [
                                    {"user": f"user:{u_b}", "relation": "friend", "object": f"user:{u_a}"},
                                    {"user": f"user:{u_a}", "relation": "friend", "object": f"user:{u_b}"},
                                ]
                            }
                        },
                        timeout=3,
                    )
                except Exception:
                    pass

    return _make


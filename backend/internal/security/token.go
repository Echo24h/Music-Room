package security

import (
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
)

// sessionTokenBytes : 32 octets = 256 bits d'entropie. Non devinable.
const sessionTokenBytes = 32

// NewSessionToken renvoie le token en clair (à donner au client, une seule
// fois) et son empreinte (à stocker en base). Le clair n'est jamais persisté.
func NewSessionToken() (token string, hash []byte, err error) {
	raw := make([]byte, sessionTokenBytes)
	if _, err := rand.Read(raw); err != nil {
		return "", nil, err
	}

	token = base64.RawURLEncoding.EncodeToString(raw)
	return token, HashSessionToken(token), nil
}

// HashSessionToken recalcule l'empreinte d'un token présenté par un client.
// SHA-256 et pas Argon2id : le token n'est pas devinable, et ce calcul tourne
// à chaque requête authentifiée.
func HashSessionToken(token string) []byte {
	sum := sha256.Sum256([]byte(token))
	return sum[:]
}

// wrapper : donne une methode a NewSessionToken pour satisfaire une interface.
type SessionTokenGenerator struct{}

func NewSessionTokenGenerator() SessionTokenGenerator {
	return SessionTokenGenerator{}
}

func (SessionTokenGenerator) NewSessionToken() (string, []byte, error) {
	return NewSessionToken()
}

func (SessionTokenGenerator) HashSessionToken(token string) []byte {
	return HashSessionToken(token)
}

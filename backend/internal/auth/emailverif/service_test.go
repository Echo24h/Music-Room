package emailverif

import (
	"bytes"
	"context"
	"errors"
	"strings"
	"testing"
	"time"

	"example.com/music-app/internal/mailer"
	"example.com/music-app/internal/token"
)

// --- doublures ---------------------------------------------------------------

type fakeCodes struct{}

func (fakeCodes) NewEmailCode() (string, []byte, error) {
	return "123456", []byte("hash-de-123456"), nil
}

func (fakeCodes) HashSessionToken(code string) []byte {
	return []byte("hash-de-" + code)
}

type fakeStore struct {
	details token.Details
	findErr error

	issuedHash    []byte
	issuedExpiry  time.Time
	issueCalled   bool
	consumeOK     bool
	consumeCalled bool
	markedUserID  int64
	markCalled    bool

	email       string
	verified    bool
	findMailErr error
}

func (f *fakeStore) FindEmail(ctx context.Context, userID int64) (string, bool, error) {
	return f.email, f.verified, f.findMailErr
}

func (f *fakeStore) Issue(ctx context.Context, userID int64, tokenHash []byte, expiresAt time.Time) error {
	f.issueCalled = true
	f.issuedHash = tokenHash
	f.issuedExpiry = expiresAt
	return nil
}

func (f *fakeStore) FindByHash(ctx context.Context, tokenHash []byte) (token.Details, error) {
	if f.findErr != nil {
		return token.Details{}, f.findErr
	}
	return f.details, nil
}

func (f *fakeStore) Consume(ctx context.Context, tokenID int64) (bool, error) {
	f.consumeCalled = true
	return f.consumeOK, nil
}

func (f *fakeStore) MarkEmailVerified(ctx context.Context, userID int64) error {
	f.markCalled = true
	f.markedUserID = userID
	return nil
}

type fakeMailer struct {
	sent   mailer.Mail
	called bool
}

func (f *fakeMailer) Send(ctx context.Context, m mailer.Mail) error {
	f.called = true
	f.sent = m
	return nil
}

var fixedNow = time.Date(2026, 8, 22, 12, 0, 0, 0, time.UTC)

func newTestService(store TokenStore, mail mailer.Mailer) *Service {
	s := NewService(store, fakeCodes{}, mail, DefaultCodeTTL)
	s.now = func() time.Time { return fixedNow }
	return s
}

// --- tests -------------------------------------------------------------------

func TestRequestCodeSendsMail(t *testing.T) {
	store := &fakeStore{}
	mail := &fakeMailer{}

	if err := newTestService(store, mail).RequestCode(context.Background(), 42, "neo@matrix.io"); err != nil {
		t.Fatalf("RequestCode: %v", err)
	}

	if !store.issueCalled {
		t.Fatal("aucun token emis")
	}
	// la base ne recoit que l'empreinte
	if bytes.Equal(store.issuedHash, []byte("123456")) {
		t.Error("le code en clair a ete stocke")
	}
	// expiration a 15 min
	if !store.issuedExpiry.Equal(fixedNow.Add(15 * time.Minute)) {
		t.Errorf("expiration = %v", store.issuedExpiry)
	}
	// le mail contient le code en clair, lui
	if !mail.called {
		t.Fatal("aucun mail envoye")
	}
	if !strings.Contains(mail.sent.Body, "123456") {
		t.Errorf("le code n'est pas dans le mail: %q", mail.sent.Body)
	}
	if mail.sent.To != "neo@matrix.io" {
		t.Errorf("destinataire = %q", mail.sent.To)
	}
}

func TestVerifyMarksEmailVerified(t *testing.T) {
	store := &fakeStore{
		details:   token.Details{ID: 7, UserID: 42, ExpiresAt: fixedNow.Add(10 * time.Minute)},
		consumeOK: true,
	}

	if err := newTestService(store, &fakeMailer{}).Verify(context.Background(), 42, "123456"); err != nil {
		t.Fatalf("Verify: %v", err)
	}

	if !store.consumeCalled {
		t.Error("le token n'a pas ete consomme")
	}
	if !store.markCalled || store.markedUserID != 42 {
		t.Errorf("email non marque verifie pour le bon user (called=%v id=%d)", store.markCalled, store.markedUserID)
	}
}

func TestVerifyRejectsIndistinguishably(t *testing.T) {
	consumed := token.Details{ID: 7, UserID: 42, ExpiresAt: fixedNow.Add(time.Hour), IsConsumed: true}
	expired := token.Details{ID: 7, UserID: 42, ExpiresAt: fixedNow.Add(-time.Second)}

	cases := []struct {
		name  string
		store *fakeStore
	}{
		{"code inconnu", &fakeStore{findErr: token.ErrNotFound}},
		{"deja consomme", &fakeStore{details: consumed}},
		{"expire", &fakeStore{details: expired}},
		{"code d'un autre compte", &fakeStore{
			details:   token.Details{ID: 7, UserID: 99, ExpiresAt: fixedNow.Add(time.Hour)},
			consumeOK: true,
		}},
		{"course perdue sur consume", &fakeStore{
			details:   token.Details{ID: 7, UserID: 42, ExpiresAt: fixedNow.Add(time.Hour)},
			consumeOK: false,
		}},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			err := newTestService(tc.store, &fakeMailer{}).Verify(context.Background(), 42, "123456")
			if !errors.Is(err, ErrInvalidCode) {
				t.Fatalf("attendu ErrInvalidCode, got %v", err)
			}
			if tc.store.markCalled {
				t.Error("email marque verifie malgre l'echec")
			}
		})
	}
}

func TestVerifyRejectsAlreadyVerified(t *testing.T) {
	store := &fakeStore{
		details: token.Details{ID: 7, UserID: 42, ExpiresAt: fixedNow.Add(time.Hour), IsEmailVerified: true},
	}

	err := newTestService(store, &fakeMailer{}).Verify(context.Background(), 42, "123456")
	if !errors.Is(err, ErrAlreadyVerified) {
		t.Fatalf("attendu ErrAlreadyVerified, got %v", err)
	}
	if store.consumeCalled {
		t.Error("token consomme alors que l'email etait deja verifie")
	}
}

func TestZeroTTLFallsBackToDefault(t *testing.T) {
	store := &fakeStore{}
	s := NewService(store, fakeCodes{}, &fakeMailer{}, 0)
	s.now = func() time.Time { return fixedNow }

	if err := s.RequestCode(context.Background(), 42, "neo@matrix.io"); err != nil {
		t.Fatalf("RequestCode: %v", err)
	}
	if !store.issuedExpiry.Equal(fixedNow.Add(DefaultCodeTTL)) {
		t.Errorf("un ttl a zero doit retomber sur 15 min, got %v", store.issuedExpiry)
	}
}

func TestResendSendsToStoredAddress(t *testing.T) {
	store := &fakeStore{email: "neo@matrix.io"}
	mail := &fakeMailer{}

	if err := newTestService(store, mail).Resend(context.Background(), 42); err != nil {
		t.Fatalf("Resend: %v", err)
	}
	if !store.issueCalled {
		t.Fatal("aucun token emis")
	}
	if mail.sent.To != "neo@matrix.io" {
		t.Errorf("destinataire = %q, attendu l'adresse en base", mail.sent.To)
	}
}

func TestResendRefusesVerifiedAccount(t *testing.T) {
	store := &fakeStore{email: "neo@matrix.io", verified: true}
	mail := &fakeMailer{}

	err := newTestService(store, mail).Resend(context.Background(), 42)
	if !errors.Is(err, ErrAlreadyVerified) {
		t.Fatalf("attendu ErrAlreadyVerified, got %v", err)
	}
	if store.issueCalled || mail.called {
		t.Error("code emis pour un compte deja verifie")
	}
}

func TestResendPropagatesLookupError(t *testing.T) {
	store := &fakeStore{findMailErr: token.ErrNotFound}

	err := newTestService(store, &fakeMailer{}).Resend(context.Background(), 42)
	if !errors.Is(err, token.ErrNotFound) {
		t.Fatalf("attendu token.ErrNotFound, got %v", err)
	}
}

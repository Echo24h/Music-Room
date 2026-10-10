//go:build integration

package media_test

import (
	"context"
	"net/http"
	"net/http/httptest"
	"os"
	"testing"
	"time"

	"example.com/music-app/internal/infra/media"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func getTestS3Store(t *testing.T) *media.Store {
	endpoint := os.Getenv("APP_S3_ENDPOINT")
	if endpoint == "" {
		endpoint = "http://127.0.0.1:9000"
	}
	bucket := os.Getenv("APP_S3_BUCKET")
	if bucket == "" {
		bucket = "test-music-room-media"
	}
	accessKey := os.Getenv("APP_S3_ACCESS_KEY")
	if accessKey == "" {
		accessKey = "admin"
	}
	secretKey := os.Getenv("APP_S3_SECRET_KEY")
	if secretKey == "" {
		secretKey = "password123"
	}

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	store, err := media.NewStore(ctx, media.S3Config{
		Endpoint:  endpoint,
		Bucket:    bucket,
		AccessKey: accessKey,
		SecretKey: secretKey,
		Region:    "us-east-1",
	})
	if err != nil {
		t.Skipf("skipping s3 integration test, rustfs unavailable at %s: %v", endpoint, err)
	}

	return store
}

func TestS3Store_Lifecycle(t *testing.T) {
	store := getTestS3Store(t)
	handler := store.Handler()

	testKey, err := media.NewObjectKey("avatars", "png")
	require.NoError(t, err)

	// 1. Initial GET should be 404
	req := httptest.NewRequest(http.MethodGet, "/media/"+testKey, nil)
	rec := httptest.NewRecorder()
	handler.ServeHTTP(rec, req)
	assert.Equal(t, http.StatusNotFound, rec.Code)

	// 2. Save image
	dummyPNG := []byte("\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR\x00\x00\x00\x01\x00\x00\x00\x01\x08\x06\x00\x00\x00\x1f\x15c4\x00\x00\x00\nIDATx\x9cc\x00\x01\x00\x00\x05\x00\x01\r\n-\xb4\x00\x00\x00\x00IEND\xaeB`\x82")
	err = store.Save(testKey, dummyPNG)
	require.NoError(t, err)

	// 3. GET should be 200 with matching content and Content-Type
	req = httptest.NewRequest(http.MethodGet, "/media/"+testKey, nil)
	rec = httptest.NewRecorder()
	handler.ServeHTTP(rec, req)
	assert.Equal(t, http.StatusOK, rec.Code)
	assert.Equal(t, "image/png", rec.Header().Get("Content-Type"))
	assert.Equal(t, dummyPNG, rec.Body.Bytes())

	// 4. Delete image
	store.Delete(testKey)

	// 5. Subsequent GET should be 404
	req = httptest.NewRequest(http.MethodGet, "/media/"+testKey, nil)
	rec = httptest.NewRecorder()
	handler.ServeHTTP(rec, req)
	assert.Equal(t, http.StatusNotFound, rec.Code)
}

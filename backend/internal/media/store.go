package media

import (
	"bytes"
	"context"
	"crypto/rand"
	"encoding/hex"
	"errors"
	"fmt"
	"io"
	"net/http"
	"path"
	"path/filepath"
	"strings"
	"time"

	"github.com/aws/aws-sdk-go-v2/aws"
	"github.com/aws/aws-sdk-go-v2/config"
	"github.com/aws/aws-sdk-go-v2/credentials"
	"github.com/aws/aws-sdk-go-v2/service/s3"
	s3types "github.com/aws/aws-sdk-go-v2/service/s3/types"
	"github.com/aws/smithy-go"
)

// S3Config defines connection and bucket settings for RustFS / S3 object storage.
type S3Config struct {
	Endpoint  string
	Bucket    string
	AccessKey string
	SecretKey string
	Region    string
}

// Store persists and serves media assets using an S3-compatible backend (RustFS).
type Store struct {
	client *s3.Client
	bucket string
}

// NewStore initializes an S3 client, verifies connectivity, and ensures the target bucket exists.
func NewStore(ctx context.Context, cfg S3Config) (*Store, error) {
	if cfg.Endpoint == "" {
		return nil, errors.New("S3 endpoint must not be empty")
	}
	if cfg.Bucket == "" {
		return nil, errors.New("S3 bucket must not be empty")
	}
	if cfg.Region == "" {
		cfg.Region = "us-east-1"
	}

	awsCfg, err := config.LoadDefaultConfig(ctx,
		config.WithRegion(cfg.Region),
		config.WithCredentialsProvider(credentials.NewStaticCredentialsProvider(cfg.AccessKey, cfg.SecretKey, "")),
	)
	if err != nil {
		return nil, fmt.Errorf("load aws config: %w", err)
	}

	client := s3.NewFromConfig(awsCfg, func(o *s3.Options) {
		o.BaseEndpoint = aws.String(cfg.Endpoint)
		o.UsePathStyle = true // Required for RustFS / MinIO
	})

	initCtx, cancel := context.WithTimeout(ctx, 5*time.Second)
	defer cancel()

	// Verify or create bucket
	_, err = client.HeadBucket(initCtx, &s3.HeadBucketInput{
		Bucket: aws.String(cfg.Bucket),
	})
	if err != nil {
		_, createErr := client.CreateBucket(initCtx, &s3.CreateBucketInput{
			Bucket: aws.String(cfg.Bucket),
		})
		if createErr != nil {
			var bne *s3types.BucketAlreadyOwnedByYou
			var bae *s3types.BucketAlreadyExists
			if !errors.As(createErr, &bne) && !errors.As(createErr, &bae) {
				return nil, fmt.Errorf("create bucket %s on %s: %w", cfg.Bucket, cfg.Endpoint, createErr)
			}
		}
	}

	return &Store{
		client: client,
		bucket: cfg.Bucket,
	}, nil
}

// Save uploads a media asset to the S3 bucket.
func (s *Store) Save(key string, data []byte) error {
	return s.SaveWithContext(context.Background(), key, data)
}

// SaveWithContext uploads a media asset to the S3 bucket with context cancellation.
func (s *Store) SaveWithContext(ctx context.Context, key string, data []byte) error {
	contentType := http.DetectContentType(data)
	if strings.HasSuffix(key, ".png") {
		contentType = "image/png"
	} else if strings.HasSuffix(key, ".jpg") || strings.HasSuffix(key, ".jpeg") {
		contentType = "image/jpeg"
	} else if strings.HasSuffix(key, ".webp") {
		contentType = "image/webp"
	}

	_, err := s.client.PutObject(ctx, &s3.PutObjectInput{
		Bucket:      aws.String(s.bucket),
		Key:         aws.String(key),
		Body:        bytes.NewReader(data),
		ContentType: aws.String(contentType),
	})
	if err != nil {
		return fmt.Errorf("s3 put object %s: %w", key, err)
	}
	return nil
}

// Delete removes an asset from the S3 bucket (best-effort, errors swallowed).
func (s *Store) Delete(key string) {
	if key == "" {
		return
	}
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	_, _ = s.client.DeleteObject(ctx, &s3.DeleteObjectInput{
		Bucket: aws.String(s.bucket),
		Key:    aws.String(key),
	})
}

// Handler returns an http.Handler that retrieves and streams media directly from S3.
func (s *Store) Handler() http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodGet && r.Method != http.MethodHead {
			http.Error(w, "method not allowed", http.StatusMethodNotAllowed)
			return
		}

		key := strings.TrimPrefix(r.URL.Path, "/media/")
		key = path.Clean(key)
		if key == "" || key == "." || strings.HasPrefix(key, "/") {
			http.NotFound(w, r)
			return
		}

		out, err := s.client.GetObject(r.Context(), &s3.GetObjectInput{
			Bucket: aws.String(s.bucket),
			Key:    aws.String(key),
		})
		if err != nil {
			var nsk *s3types.NoSuchKey
			var notFound *s3types.NotFound
			var apiErr smithy.APIError
			if errors.As(err, &nsk) || errors.As(err, &notFound) || (errors.As(err, &apiErr) && (apiErr.ErrorCode() == "NoSuchKey" || apiErr.ErrorCode() == "NotFound" || apiErr.ErrorCode() == "AccessDenied")) {
				http.NotFound(w, r)
				return
			}
			http.Error(w, "failed to retrieve media", http.StatusInternalServerError)
			return
		}
		defer out.Body.Close()

		if out.ContentType != nil && *out.ContentType != "" {
			w.Header().Set("Content-Type", *out.ContentType)
		} else {
			w.Header().Set("Content-Type", "application/octet-stream")
		}

		if out.ContentLength != nil && *out.ContentLength > 0 {
			w.Header().Set("Content-Length", fmt.Sprintf("%d", *out.ContentLength))
		}

		if out.ETag != nil && *out.ETag != "" {
			w.Header().Set("ETag", *out.ETag)
		}

		w.Header().Set("Cache-Control", "public, max-age=86400")

		if r.Method == http.MethodHead {
			w.WriteHeader(http.StatusOK)
			return
		}

		_, _ = io.Copy(w, out.Body)
	})
}

// NewObjectKey generates a non-guessable random key under prefix with the given extension.
func NewObjectKey(prefix, ext string) (string, error) {
	raw := make([]byte, 16)
	if _, err := rand.Read(raw); err != nil {
		return "", err
	}
	return filepath.Join(prefix, hex.EncodeToString(raw)+"."+ext), nil
}

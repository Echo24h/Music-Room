package ingest

import (
	"context"
	"fmt"

	"github.com/jackc/pgx/v5"
)

// runCuratorStage ensures the system curator account exists and returns its internal user ID.
func runCuratorStage(ctx context.Context, tx pgx.Tx) (int64, error) {
	var systemUserID int64
	row := tx.QueryRow(ctx, "SELECT id FROM users WHERE email = $1", "system@musicroom.internal")
	if err := row.Scan(&systemUserID); err != nil {
		err = tx.QueryRow(ctx, `
			INSERT INTO users (email, display_name, status)
			VALUES ('system@musicroom.internal', 'Music Room Curator', 'active')
			RETURNING id
		`).Scan(&systemUserID)
		if err != nil {
			return 0, fmt.Errorf("failed to create system user: %w", err)
		}
	}
	return systemUserID, nil
}

CREATE TABLE submissions (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    type VARCHAR(100) NOT NULL,
    description TEXT NOT NULL,
    body TEXT NOT NULL,
    predicted_difficulty VARCHAR(50) NOT NULL,
    is_scam BOOLEAN NOT NULL,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'pending',
    specific_data JSONB DEFAULT '{}'::jsonb
);

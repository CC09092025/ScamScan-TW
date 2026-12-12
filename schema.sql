
-- Shared scenario information
CREATE TABLE IF NOT EXISTS scenarios (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    category VARCHAR(100) NOT NULL,
    difficulty VARCHAR(50) NOT NULL,
    completed BOOLEAN NOT NULL DEFAULT FALSE,
    is_scam BOOLEAN NOT NULL,
    explanation TEXT NOT NULL
);

-- Email-specific information
CREATE TABLE IF NOT EXISTS email_scenarios (
    scenario_id INTEGER PRIMARY KEY
        REFERENCES scenarios(id) ON DELETE CASCADE,
    subject TEXT NOT NULL,
    sender_name VARCHAR(255) NOT NULL,
    sender_address VARCHAR(255) NOT NULL,
    timestamp TEXT,
    recipient VARCHAR(255),
    greeting TEXT,
    paragraphs JSONB NOT NULL DEFAULT '[]'::jsonb,
    cta JSONB,
    signature_name VARCHAR(255),
    signature_company VARCHAR(255),
    attachments JSONB NOT NULL DEFAULT '[]'::jsonb
);

-- Text-message information
CREATE TABLE IF NOT EXISTS text_scenarios (
    scenario_id INTEGER PRIMARY KEY
        REFERENCES scenarios(id) ON DELETE CASCADE,
    sender_name VARCHAR(255) NOT NULL,
    sender_number VARCHAR(50),
    date_label VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS text_messages (
    id SERIAL PRIMARY KEY,
    scenario_id INTEGER NOT NULL
        REFERENCES text_scenarios(scenario_id) ON DELETE CASCADE,
    message_key VARCHAR(50) NOT NULL,
    direction VARCHAR(20) NOT NULL,
    timestamp VARCHAR(50),
    UNIQUE (scenario_id, message_key)
);

CREATE TABLE IF NOT EXISTS text_message_sentences (
    id SERIAL PRIMARY KEY,
    message_id INTEGER NOT NULL
        REFERENCES text_messages(id) ON DELETE CASCADE,
    sentence_order INTEGER NOT NULL,
    sentence TEXT NOT NULL,
    UNIQUE (message_id, sentence_order)
);

-- Scenario feedback and explanations
CREATE TABLE IF NOT EXISTS scenario_red_flags (
    id SERIAL PRIMARY KEY,
    scenario_id INTEGER NOT NULL
        REFERENCES scenarios(id) ON DELETE CASCADE,
    field VARCHAR(255) NOT NULL,
    reason TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS bonus_responses (
    id SERIAL PRIMARY KEY,
    scenario_id INTEGER NOT NULL
        REFERENCES scenarios(id) ON DELETE CASCADE,
    prompt TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS bonus_response_options (
    id SERIAL PRIMARY KEY,
    bonus_response_id INTEGER NOT NULL
        REFERENCES bonus_responses(id) ON DELETE CASCADE,
    tier VARCHAR(50) NOT NULL,
    response_text TEXT NOT NULL,
    explanation TEXT NOT NULL
);



-- Website-specific information
CREATE TABLE IF NOT EXISTS website_scenarios (
    scenario_id INTEGER PRIMARY KEY
        REFERENCES scenarios(id) ON DELETE CASCADE,
    url TEXT NOT NULL,
    page_title VARCHAR(255) NOT NULL
);

CREATE TABLE IF NOT EXISTS website_blocks (
    id SERIAL PRIMARY KEY,
    scenario_id INTEGER NOT NULL
        REFERENCES website_scenarios(scenario_id) ON DELETE CASCADE,
    block_order INTEGER NOT NULL,
    block_type VARCHAR(50) NOT NULL,
    content JSONB NOT NULL DEFAULT '{}'::jsonb,
    UNIQUE (scenario_id, block_order)
 );

-- Accounts
CREATE TABLE IF NOT EXISTS accounts (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMP,
    can_submit BOOLEAN NOT NULL DEFAULT TRUE
);

-- User-submitted scenarios awaiting review.
CREATE TABLE IF NOT EXISTS submissions (
    id SERIAL PRIMARY KEY,
    account_id INTEGER REFERENCES accounts(id) ON DELETE SET NULL,
    name VARCHAR(255) NOT NULL,
    type VARCHAR(100) NOT NULL,
    description TEXT NOT NULL,
    body TEXT NOT NULL,
    predicted_difficulty VARCHAR(50) NOT NULL,
    is_scam BOOLEAN NOT NULL,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) DEFAULT 'pending',
    specific_data JSONB DEFAULT '{}'::jsonb
);

-- Scenario results saved for a signed-in account. The account is the
-- owner of the row; there is no way to store a result without one.
CREATE TABLE account_scenario_results (
    id SERIAL PRIMARY KEY,
    account_id INTEGER NOT NULL
        REFERENCES accounts(id) ON DELETE CASCADE,
    scenario_id INTEGER NOT NULL
        REFERENCES scenarios(id) ON DELETE CASCADE,
    outcome VARCHAR(20) NOT NULL,
    details JSONB NOT NULL DEFAULT '{}'::jsonb,
    completed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (account_id, scenario_id),
    CHECK (outcome IN ('complete', 'incorrect', 'missed'))
);

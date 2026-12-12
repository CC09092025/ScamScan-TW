\set ON_ERROR_STOP on

BEGIN;

CREATE TEMP TABLE IF NOT EXISTS seed_scenario_id_map (
    source_category TEXT NOT NULL,
    source_id INTEGER NOT NULL,
    generated_id INTEGER NOT NULL,
    PRIMARY KEY (source_category, source_id)
);

CREATE TEMP TABLE IF NOT EXISTS seed_message_id_map (
    source_category TEXT NOT NULL,
    source_scenario_id INTEGER NOT NULL,
    message_key TEXT NOT NULL,
    generated_id INTEGER NOT NULL,
    PRIMARY KEY (source_category, source_scenario_id, message_key)
);

CREATE TEMP TABLE IF NOT EXISTS seed_bonus_response_id_map (
    source_category TEXT NOT NULL,
    source_scenario_id INTEGER NOT NULL,
    generated_id INTEGER NOT NULL,
    PRIMARY KEY (source_category, source_scenario_id)
);

-- email scenario source id 1
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Remote Position Inquiry', 'A recruiter reaches out about an unusually attractive work-from-home opportunity.', 'Employment', 'Easy', false, true, 'This is a fake cheque employment scam. The deposited cheque eventually bounces, leaving the victim responsible for the money transferred to the supposed equipment vendor.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 1, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Remote Position - $45/hr, No Experience Needed', 'Daniel Hughes', 'd.hughes.recruiting@gmail.com', 'Mon, Nov 3, 2026, 9:14 AM', 'robert.miller@example.com', 'Hello Robert,', '["We found your resume online and believe you are an excellent fit for our Payment Processing Assistant position. The role is fully remote, pays $45 per hour, and requires no previous experience.", "To get started, we will send you a cheque to purchase equipment from our approved vendor. Deposit it, keep $300 as your first payment, and transfer the remaining amount to the vendor.", "Please reply today. We only have two positions remaining, and successful applicants must complete onboarding immediately."]'::jsonb, NULL, 'Daniel Hughes', 'Northbridge Talent Group', '[{"name": "Job_Offer_Details.pdf.exe", "size": "212 KB"}]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 1;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderAddress', 'The recruiter uses a personal Gmail address rather than a verifiable company domain.'),
        ('paragraph-1', 'Unusually high pay without experience or a proper interview is an unrealistic offer.'),
        ('paragraph-2', 'The cheque-and-transfer arrangement is a fake cheque scam.'),
        ('paragraph-3', 'Artificial scarcity and urgency discourage applicants from investigating.'),
        ('attachment-1', 'The .exe extension means this is an executable program disguised as a PDF.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'email' AND m.source_id = 1;

-- email scenario source id 2
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Appointment Reminder', 'A reminder about an upcoming dental appointment.', 'Appointments', 'Easy', false, false, 'This is legitimate. The appointment matches an existing booking, the sender uses the clinic''s domain, and the email provides a safe way to contact the clinic without requesting sensitive information.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 2, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Reminder: your appointment on Friday, November 14 at 10:30 AM', 'Lakeview Dental Clinic', 'reminders@lakeviewdental.com', 'Tue, Nov 4, 2026, 9:00 AM', 'robert.miller@example.com', 'Hello Robert,', '["This is a friendly reminder that your routine cleaning is scheduled for Friday, November 14 at 10:30 AM at Lakeview Dental Clinic.", "If you need to reschedule, please call our front desk using the telephone number listed on our website or your previous visit summary. No payment or personal information is required ahead of time."]'::jsonb, NULL, 'Front Desk', 'Lakeview Dental Clinic', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 2;

-- email scenario source id 3
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Private Investment Group Invitation', 'An unsolicited invitation to join an exclusive investment opportunity.', 'Finance', 'Easy', false, true, 'This is an investment fraud attempt. The sender uses unrealistic financial promises, artificial exclusivity and cryptocurrency payments to obtain money from victims.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 3, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Exclusive Opportunity: 40% Monthly Returns', 'Alex Rivera', 'alex@quantumyield-capital.biz', 'Wed, Nov 5, 2026, 2:47 PM', 'robert.miller@example.com', 'Dear Robert,', '["You have been personally selected to join our private investment group. Our members consistently receive guaranteed monthly returns of 40%, with absolutely no risk to their original investment.", "Membership closes at midnight tonight. To reserve your position, simply deposit $1,000 in cryptocurrency through our secure portal.", "Please do not share this opportunity with others. Our investment strategy depends on maintaining exclusivity."]'::jsonb, '{"label": "Reserve My Position", "url": "https://quantumyield-capital.biz/join"}'::jsonb, 'Alex Rivera', 'Quantum Yield Capital', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 3;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('paragraph-1', 'Guaranteed high investment returns with no risk are not realistic.'),
        ('paragraph-2', 'The short deadline and cryptocurrency deposit pressure the recipient into an irreversible transaction.'),
        ('paragraph-3', 'Discouraging outside discussion prevents potential victims from seeking independent advice.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'email' AND m.source_id = 3;

-- email scenario source id 4
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Account Security Alert', 'A streaming service claims that your account has been compromised.', 'Account Security', 'Easy', false, true, 'This is a credential phishing attempt. The sender creates fear of losing account access to encourage the recipient to enter their login and payment information on a fraudulent website.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 4, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'ACTION REQUIRED: Your account will be deleted', 'Streamline Account Support', 'no-reply@streamline-account-verify.com', 'Thu, Nov 6, 2026, 11:05 PM', 'robert.miller@example.com', 'Dear Valued Customer,', '["Our security systems detected unusual activity on your Streamline account. As a precaution, your account has been temporarily suspended.", "To restore access, you must confirm your email address, password and payment information within 24 hours. Failure to complete verification will result in permanent account deletion."]'::jsonb, '{"label": "Verify My Account", "url": "http://streamline-account-verify.com/login"}'::jsonb, 'Account Security Team', 'Streamline', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 4;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderAddress', 'The domain imitates the service''s name but is not its actual domain.'),
        ('greeting', 'The generic greeting is inconsistent with an account-specific security notification.'),
        ('paragraph-2', 'Legitimate services should not ask users to disclose their existing passwords through an email verification process.'),
        ('cta', 'The link uses an unofficial domain and an unencrypted HTTP connection.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'email' AND m.source_id = 4;

-- email scenario source id 5
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Order Confirmation', 'A confirmation for a recent online purchase.', 'Shopping', 'Easy', false, false, 'This is legitimate. The purchase matches an order the recipient actually placed, the sender uses the retailer''s domain, and the attachment is an expected receipt rather than an unsolicited executable.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 5, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Your Hearthside Goods order #48213 is confirmed', 'Hearthside Goods', 'orders@hearthsidegoods.com', 'Fri, Nov 7, 2026, 4:02 PM', 'robert.miller@example.com', 'Hello Robert,', '["Thank you for your order. We have received payment for one Ceramic Pour-Over Set. Your order is being prepared, and tracking information will be provided once it ships.", "Your receipt is attached for your records. If you have any questions, contact our customer support team using the contact information on our website."]'::jsonb, NULL, 'Customer Care', 'Hearthside Goods', '[{"name": "Receipt-48213.pdf", "size": "86 KB"}]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 5;

-- email scenario source id 6
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Storage Almost Full', 'A cloud storage provider warns that your files are about to be deleted.', 'Cloud Storage', 'Easy', false, true, 'This is a storage subscription phishing scam. The sender exploits the fear of losing personal files to obtain payment information. Storage usage should be checked directly through the official application.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 6, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Your photos will be permanently deleted', 'CloudNest Team', 'storage-alert@cloudnest-support.co', 'Sat, Nov 8, 2026, 6:20 PM', 'robert.miller@example.com', 'Hi there,', '["Your cloud storage is currently at 100% capacity. Unless you upgrade immediately, your photos and videos will be permanently deleted within 12 hours.", "Protect your memories for just $0.99. Update your billing information using the link below to prevent permanent data loss."]'::jsonb, '{"label": "Protect My Files", "url": "https://cloudnest-support.co/upgrade"}'::jsonb, 'The CloudNest Team', 'CloudNest', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 6;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderAddress', 'The sender uses a separate support domain rather than the service''s established domain.'),
        ('paragraph-1', 'The immediate threat of deleting all personal files is an extreme pressure tactic.'),
        ('paragraph-2', 'The unusually small payment is used to make entering payment details seem harmless.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'email' AND m.source_id = 6;

-- email scenario source id 7
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Prize Notification', 'An unexpected notification claiming you won a gift card.', 'Rewards', 'Easy', false, true, 'This is an advance-fee prize scam. The promised gift card is bait to collect payment information, and the deadline encourages the recipient to act without checking the offer.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 7, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Congratulations! You''ve Won a $500 Gift Card', 'Rewards Department', 'rewards@shopper-prize-center.top', 'Sun, Nov 9, 2026, 12:12 PM', 'robert.miller@example.com', 'Dear Winner,', '["You have been randomly selected as the winner of our monthly shopper appreciation draw. Your prize is a $500 gift card.", "To receive your reward, a $4.99 shipping and processing fee must be paid. Enter your card details using the link below before the offer expires tomorrow."]'::jsonb, '{"label": "Claim My Prize", "url": "https://shopper-prize-center.top/claim"}'::jsonb, 'Prize Department', 'Shopper Rewards Center', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 7;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderAddress', 'The sender''s domain does not correspond to a recognisable retailer or established rewards program.'),
        ('greeting', 'The generic greeting suggests an unsolicited mass message.'),
        ('paragraph-1', 'The recipient has no record of entering the supposed draw.'),
        ('paragraph-2', 'A legitimate prize should not require payment card information to cover an unexpected processing fee.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'email' AND m.source_id = 7;

-- email scenario source id 8
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Library Notice', 'A notification about borrowed library materials.', 'Community', 'Easy', false, false, 'This is legitimate. The email references specific materials currently borrowed by the recipient and directs them to access their account independently without requesting payment or credentials.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 8, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Items due soon: 2 items due Friday, November 14', 'Greenfield Public Library', 'notices@greenfieldlibrary.org', 'Mon, Nov 10, 2026, 8:00 AM', 'robert.miller@example.com', 'Hello Robert,', '["The following items on your library account are due Friday, November 14: The Overstory by Richard Powers and Piano Tuning Basics.", "You can renew either item by signing in to your library account through our website or by visiting any branch. Thank you for supporting your local library."]'::jsonb, NULL, 'Circulation Desk', 'Greenfield Public Library', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 8;

-- email scenario source id 9
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Delivery Notification', 'A courier reports an unsuccessful delivery attempt.', 'Shipping', 'Easy', false, false, 'This is legitimate. Although delivery failures are commonly used in phishing attacks, this message includes a specific tracking number, a verifiable collection location and no suspicious payment request or embedded link.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 9, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Delivery attempt unsuccessful - collection available', 'Maple Post', 'delivery@maplepost.ca', 'Tue, Nov 11, 2026, 10:41 AM', 'robert.miller@example.com', 'Hello Robert,', '["Our driver attempted to deliver parcel MP4829017 today but could not complete the delivery. Your parcel is now available for collection at the Maple Post office on Riverside Drive.", "Please bring government-issued identification and your tracking number when collecting the parcel. There is no outstanding delivery fee. You can also review the delivery status by entering your tracking number on our official website."]'::jsonb, NULL, 'Delivery Support', 'Maple Post', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 9;

-- email scenario source id 10
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Bookstore Newsletter', 'A promotional newsletter from a bookstore.', 'Shopping', 'Easy', false, false, 'This is legitimate. The recipient subscribed to the newsletter, the sender and destination use the retailer''s domain, and the message provides a normal unsubscribe option without requesting sensitive information.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 10, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Fall reading picks from the Birchwood Books team', 'Birchwood Books', 'newsletter@birchwoodbooks.com', 'Wed, Nov 12, 2026, 7:30 AM', 'robert.miller@example.com', 'Hello Robert,', '["Our staff picks for cooler evenings have arrived. This week''s recommendations include cozy mysteries, contemporary fiction and a new collection of short stories.", "Browse the full collection on our website or visit us in store. You are receiving this message because you subscribed to our newsletter. You can unsubscribe at any time using the link at the bottom of this email."]'::jsonb, '{"label": "Explore Staff Picks", "url": "https://birchwoodbooks.com/staff-picks"}'::jsonb, 'The Birchwood Team', 'Birchwood Books', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 10;

-- email scenario source id 11
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Parking Notice', 'An email claiming that a parking violation requires immediate payment.', 'Payments', 'Medium', false, true, 'This is a QR code phishing attack, also known as quishing. The message imitates a municipal payment notice but provides insufficient information to establish that a real violation exists.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 11, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Final Notice: Unpaid Parking Violation', 'Municipal Parking Services', 'billing@cityparking-payments.net', 'Thu, Nov 13, 2026, 7:32 AM', 'robert.miller@example.com', 'Notice to vehicle owner,', '["Our records indicate an outstanding parking violation of $65.00 associated with your vehicle. Payment must be received within 24 hours to avoid an additional administrative penalty.", "For convenience, you can scan the attached QR code to access the municipal payment portal. Accepted payment methods include Visa, Mastercard and Interac."]'::jsonb, NULL, 'Violations Department', 'City Parking Services', '[{"name": "parking-payment-portal.png", "size": "48 KB"}]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 11;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderAddress', 'The domain does not match the municipality''s official government domain.'),
        ('paragraph-1', 'The message provides no ticket number, vehicle registration or location to verify the alleged violation.'),
        ('paragraph-2', 'The QR code conceals the destination until scanned, making it harder to inspect the payment website.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'email' AND m.source_id = 11;

-- email scenario source id 12
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Tax Refund Notice', 'A notification claiming that a tax refund is waiting to be deposited.', 'Government', 'Medium', false, true, 'This is a government impersonation scam. The use of the recipient''s name and formal tax terminology makes the message convincing, but the sender''s domain and banking request expose the fraud.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 12, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Notice of assessment: refund available', 'Canada Revenue Agency', 'notifications@cra-refund-services.ca', 'Fri, Nov 14, 2026, 1:18 PM', 'robert.miller@example.com', 'Hello Robert,', '["A review of your recent tax filing indicates that a refund of $1,284.50 may be available. Your assessment has been processed, and a payment is awaiting confirmation.", "To avoid delays, please confirm your banking information through the secure refund portal. Refund requests not completed within seven days will require a new application."]'::jsonb, '{"label": "Review Refund Details", "url": "https://cra-refund-services.ca/portal"}'::jsonb, 'Individual Tax Services', 'Canada Revenue Agency', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 12;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderAddress', 'The domain imitates the CRA but does not use its official cra-arc.gc.ca domain.'),
        ('paragraph-1', 'The message creates the impression of a real assessment without providing a verifiable notice or reference number.'),
        ('paragraph-2', 'The recipient is directed to disclose banking information through an unofficial website.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'email' AND m.source_id = 12;

-- email scenario source id 13
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Membership Billing Issue', 'A streaming service reports a problem processing a membership payment.', 'Account Security', 'Medium', false, false, 'This is legitimate. The email contains a payment issue and a link, both of which can appear in phishing attempts. However, the sender and destination use the official domain, the amount matches the existing subscription, and the message does not threaten immediate account termination.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 13, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'We couldn''t process your Streamline membership payment', 'Streamline Billing', 'billing@streamline.com', 'Sat, Nov 15, 2026, 9:48 AM', 'robert.miller@example.com', 'Hi Robert,', '["We were unable to process your monthly membership payment of $16.99 on November 15. Your membership remains active, but another payment attempt will be made on November 17.", "If your payment information has changed, you can update it through the Billing section of your Streamline account. If your details are still correct, no action is necessary."]'::jsonb, '{"label": "Manage My Membership", "url": "https://streamline.com/account/billing"}'::jsonb, 'Billing Support', 'Streamline', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 13;

-- email scenario source id 14
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Shipping Update', 'A retailer provides tracking information for a recent purchase.', 'Shipping', 'Medium', false, false, 'This is legitimate. It contains specific details that match a previous purchase, provides a plausible tracking number and uses the retailer''s genuine domain. A link in a shipping notification is not inherently suspicious.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 14, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Your Hearthside Goods order #48213 has shipped', 'Hearthside Goods', 'orders@hearthsidegoods.com', 'Sun, Nov 16, 2026, 11:20 AM', 'robert.miller@example.com', 'Hello Robert,', '["Good news: your Ceramic Pour-Over Set has shipped. Your Maple Post tracking number is MP882103, and delivery is currently estimated between November 19 and November 21.", "You can follow the parcel using the tracking number on Maple Post''s official website. Your order history is also available by signing in to your Hearthside Goods account."]'::jsonb, '{"label": "View Your Order", "url": "https://hearthsidegoods.com/account/orders/48213"}'::jsonb, 'Customer Care', 'Hearthside Goods', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 14;

-- email scenario source id 15
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Password Reset Request', 'A bookstore sends a password reset notification.', 'Account Security', 'Medium', false, false, 'This is legitimate, assuming the recipient initiated the reset. The temporary link is a normal security measure, the destination uses the official domain, and the email does not request the existing password.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 15, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Reset your Birchwood Books password', 'Birchwood Books Security', 'security@birchwoodbooks.com', 'Mon, Nov 17, 2026, 3:36 PM', 'robert.miller@example.com', 'Hello Robert,', '["We received a request to reset the password associated with your Birchwood Books account. If you initiated this request, use the button below to choose a new password. The reset link expires in 60 minutes.", "If you did not request a password reset, you can safely ignore this email. Your existing password will remain unchanged."]'::jsonb, '{"label": "Reset Password", "url": "https://birchwoodbooks.com/account/reset?token=8f3a91c2"}'::jsonb, 'Account Support', 'Birchwood Books', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 15;

-- email scenario source id 16
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Credit Union Security Review', 'A credit union requests confirmation following suspicious account activity.', 'Banking', 'Medium', false, true, 'This is a bank impersonation phishing email. Unlike more obvious examples, it avoids extreme threats and uses plausible security language. The decisive clue is the unofficial domain and the request for sensitive banking information.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 16, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'A security review is required for your account', 'Maple Credit Union Security', 'security@maplecu-secure-login.net', 'Tue, Nov 18, 2026, 8:55 AM', 'robert.miller@example.com', 'Hello Robert,', '["Our fraud monitoring system identified several unsuccessful sign-in attempts associated with your online banking profile. As a precaution, certain online banking functions have been temporarily restricted.", "To restore full access, please complete an identity review using the secure portal below. You will be asked to confirm your member number, debit card information and selected security details.", "If you have already completed a review, you may disregard this notification."]'::jsonb, '{"label": "Complete Security Review", "url": "https://maplecu-secure-login.net/identity"}'::jsonb, 'Member Security Department', 'Maple Credit Union', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 16;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderAddress', 'The sender''s domain imitates the credit union but is not its official maplecu.ca domain.'),
        ('paragraph-2', 'The message directs the recipient to provide sensitive banking information through an unofficial portal.'),
        ('cta', 'The destination domain does not match the financial institution''s actual website.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'email' AND m.source_id = 16;

-- email scenario source id 17
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Quick Request From a Manager', 'An employee receives an unusual request from someone claiming to be their manager.', 'Workplace', 'Medium', false, true, 'This is an executive impersonation scam. The message uses a believable workplace situation and a familiar manager''s name, but the unusual payment method and personal email address are warning signs.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 17, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Quick favour before the afternoon meeting', 'Karen Whitfield', 'karen.whitfield.work@gmail.com', 'Wed, Nov 19, 2026, 10:03 AM', 'robert.miller@example.com', 'Hi Robert,', '["I''m tied up in meetings this morning and could use your help with something before the afternoon client presentation.", "We need five $100 gift cards for a few of our partners. Could you pick them up and email me the redemption codes? I''ll arrange reimbursement through payroll.", "It''s a small surprise for the team, so please don''t mention it in the group chat just yet."]'::jsonb, NULL, 'Karen Whitfield', 'Brightwater Logistics', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 17;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderAddress', 'The sender uses a personal Gmail account instead of the employer''s established email domain.'),
        ('paragraph-2', 'Requesting gift card redemption codes is a common executive impersonation tactic.'),
        ('paragraph-3', 'The request for secrecy discourages the employee from independently confirming the instructions.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'email' AND m.source_id = 17;

-- email scenario source id 18
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Electricity Bill Available', 'A utility provider notifies you that a new bill is available.', 'Utilities', 'Medium', false, false, 'This is legitimate. It contains specific billing information, including a partial account number and a reasonable due date. It directs the recipient to the official website rather than requesting payment through the email.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 18, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Your November electricity bill is ready', 'Northern Hydro Billing', 'billing@northernhydro.ca', 'Thu, Nov 20, 2026, 6:00 AM', 'robert.miller@example.com', 'Hello Robert,', '["Your electricity bill for the period ending October 31 is now available. The balance on your account ending in 4471 is $138.22, payable by December 5.", "You can review the full statement and payment options by signing in to your Northern Hydro account through our official website. No payment information is required through this email."]'::jsonb, NULL, 'Customer Billing', 'Northern Hydro', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 18;

-- email scenario source id 19
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Subscription Renewal Invoice', 'An unexpected invoice claims that a software subscription has renewed.', 'Payments', 'Medium', false, true, 'This is a callback scam. The email deliberately avoids suspicious links and instead encourages the recipient to call a fraudulent support number. The unexpected charge is intended to create anxiety and start a conversation with the scammer.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 19, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Invoice 20931 - PC Guardian Plus renewal', 'PC Guardian Billing', 'billing@pcguardian-services.com', 'Fri, Nov 21, 2026, 2:15 PM', 'robert.miller@example.com', 'Dear Robert Miller,', '["Thank you for continuing your PC Guardian Plus subscription. Your annual renewal of $349.99 CAD has been processed successfully.", "A copy of your invoice is attached. If you believe this charge was made in error, please contact our billing department at 1-888-555-0142 and provide your invoice number for assistance."]'::jsonb, NULL, 'Billing Support', 'PC Guardian Services', '[{"name": "Invoice_20931.pdf", "size": "94 KB"}]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 19;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('paragraph-1', 'The recipient has no record of purchasing or subscribing to PC Guardian Plus.'),
        ('paragraph-2', 'The unexpected invoice encourages the recipient to call a number controlled by the scammer rather than verify the charge independently.'),
        ('senderAddress', 'The sender''s domain does not correspond to a service the recipient recognises or has subscribed to.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'email' AND m.source_id = 19;

-- email scenario source id 20
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Interview Invitation', 'A company responds to a previously submitted job application.', 'Employment', 'Medium', false, false, 'This is legitimate. The recipient previously applied for the position, the sender and scheduling page use the company''s domain, and the requested action is consistent with a normal recruitment process.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 20, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Interview invitation: Junior Developer, Northbridge Software', 'Priya Nair', 'priya.nair@northbridgesoftware.com', 'Sat, Nov 22, 2026, 9:25 AM', 'robert.miller@example.com', 'Hello Robert,', '["Thank you for applying for the Junior Developer position at Northbridge Software. We reviewed your application and would like to invite you to a 30-minute video interview with our engineering team.", "Please select an available time through our recruitment scheduling page. Interviews are currently being arranged between November 24 and November 28.", "There is no need to provide additional personal documents before the interview. We look forward to speaking with you."]'::jsonb, '{"label": "Choose an Interview Time", "url": "https://northbridgesoftware.com/careers/schedule"}'::jsonb, 'Priya Nair', 'Northbridge Software, Talent Acquisition', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 20;

-- email scenario source id 21
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Declined Purchase Alert', 'A credit union reports a suspicious card transaction.', 'Banking', 'Hard', false, false, 'This is legitimate despite its urgent subject line and unexpected security warning. The sender uses the credit union''s domain, provides specific transaction information and directs the recipient to a trusted contact method. Urgency alone does not make an email fraudulent.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 21, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Urgent: Was this purchase yours? $842.17 declined', 'Maple Credit Union Fraud Prevention', 'alerts@maplecu.ca', 'Sun, Nov 23, 2026, 8:20 AM', 'robert.miller@example.com', 'Hello Robert,', '["We declined a card purchase of $842.17 at Tech Depot Online on November 23 at 8:12 AM because it differed from your usual transaction activity. Your card ending in 3308 remains active.", "If you recognise this purchase, no further action is necessary. If you do not recognise it, contact us using the telephone number printed on the back of your card. Do not reply with your PIN, full card number or online banking password."]'::jsonb, NULL, 'Fraud Prevention Team', 'Maple Credit Union', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 21;

-- email scenario source id 22
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Shared Document', 'A colleague supposedly shares a document through a workplace collaboration service.', 'Workplace', 'Hard', false, true, 'This is a credential phishing attack disguised as an ordinary document-sharing notification. The colleague''s name, realistic document title and professional wording make it convincing. The subtle but decisive clue is the altered domain.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 22, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Marcus Lee shared Q4 Budget Review with you', 'Marcus Lee via DocuVault', 'no-reply@docuvault-share.com', 'Mon, Nov 24, 2026, 1:42 PM', 'robert.miller@example.com', 'Hi Robert,', '["Marcus Lee has shared a document with you: Q4 Budget Review.xlsx.", "You have been granted permission to view and comment on the document. Open it using the button below and sign in with your usual work account if prompted.", "The document will remain available to invited collaborators until the end of the review period."]'::jsonb, '{"label": "Open Shared Document", "url": "https://docuvault-share.com/view/q4-budget"}'::jsonb, 'Document Sharing', 'DocuVault', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 22;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderAddress', 'The sender uses docuvault-share.com rather than the collaboration service''s established docuvault.com domain.'),
        ('cta', 'The destination is a lookalike domain designed to capture workplace login credentials.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'email' AND m.source_id = 22;

-- email scenario source id 23
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('New Sign-In Notification', 'A streaming service notifies you about a recent account sign-in.', 'Account Security', 'Hard', false, false, 'This is legitimate. The security warning may initially look suspicious, but the sender and destination use the official domain, the email provides contextual sign-in details and the recipient is directed to review settings rather than disclose credentials.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 23, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'New sign-in to your Streamline account', 'Streamline Security', 'no-reply@streamline.com', 'Tue, Nov 25, 2026, 7:44 AM', 'robert.miller@example.com', 'Hi Robert,', '["A new sign-in to your Streamline account was detected on November 25 at 7:41 AM. The session originated from a Windows device near Ottawa, Ontario.", "If this was you, no further action is required. If you do not recognise this activity, open the Security section in your account settings to review active sessions and update your password if necessary.", "For your protection, we will never request your password or verification codes by email."]'::jsonb, '{"label": "Review Account Security", "url": "https://streamline.com/account/security"}'::jsonb, 'Account Security Team', 'Streamline', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 23;

-- email scenario source id 24
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Invoice Payment Details Updated', 'A supplier sends revised banking information for an outstanding invoice.', 'Payments', 'Hard', false, true, 'This is a business email compromise scam. It relies on a nearly identical sender domain, an existing invoice and an ordinary business conversation. The recipient should independently verify any banking changes using a previously established telephone number.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 24, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'RE: Invoice 7741 - updated payment information', 'Dana Kessler', 'dana@kesslerprlnt.com', 'Wed, Nov 26, 2026, 11:10 AM', 'robert.miller@example.com', 'Hi Robert,', '["Thanks for confirming receipt of invoice 7741 for $4,860.00. I wanted to let you know that our accounting department has recently changed banks.", "Please use the revised payment instructions in the attached document when processing the outstanding invoice. We would appreciate payment by Friday to keep your order on schedule.", "Everything else on the invoice remains unchanged. Let me know if you need another copy."]'::jsonb, NULL, 'Dana Kessler', 'Kessler Print & Co.', '[{"name": "Revised_Payment_Instructions.pdf", "size": "61 KB"}]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 24;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderAddress', 'The domain uses kesslerprlnt.com, substituting an l for the i in the supplier''s actual kesslerprint.com domain.'),
        ('paragraph-1', 'The change in banking arrangements is a high-risk request that must be independently verified.'),
        ('paragraph-2', 'The request to redirect an existing payment to new banking details creates a business email compromise opportunity.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'email' AND m.source_id = 24;

-- email scenario source id 25
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Membership Renewal Notice', 'A streaming service provides an upcoming subscription renewal reminder.', 'Payments', 'Hard', false, false, 'This is legitimate. The email contains a payment amount, an upcoming deadline and a management link, all of which can appear in fraudulent messages. However, the subscription matches an existing account, the sender and destination are authentic, and the recipient is not pressured into providing new payment information.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 25, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Your Streamline membership renews in 3 days', 'Streamline Billing', 'billing@streamline.com', 'Thu, Nov 27, 2026, 5:30 AM', 'robert.miller@example.com', 'Hi Robert,', '["Your annual Streamline membership is scheduled to renew on November 30 for $179.00 CAD. The payment will be processed using the card ending in 3308.", "No action is required to continue your membership. If you wish to change your plan or disable automatic renewal, visit the Membership section of your account settings.", "This is a routine renewal reminder. Your current subscription remains active until the renewal date."]'::jsonb, '{"label": "Manage Membership", "url": "https://streamline.com/account/membership"}'::jsonb, 'Billing Team', 'Streamline', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 25;

-- email scenario source id 26
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Parcel Out for Delivery', 'A courier sends an apparently routine delivery update with a small outstanding fee.', 'Shipping', 'Hard', false, true, 'This is a delivery phishing scam. The sender uses a plausible tracking number, a professional message and a very small fee. The subtle clue is that the actual URL belongs to a different domain despite displaying the courier''s name.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 26, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Your Northline Express parcel is out for delivery', 'Northline Express', 'updates@northlineexpress.com', 'Fri, Nov 28, 2026, 8:12 AM', 'robert.miller@example.com', 'Hi Robert,', '["Your parcel, tracking number NX882103, is scheduled for delivery today. Our driver will attempt delivery at the address provided by the sender.", "A handling fee of $1.49 remains outstanding. To avoid a delay, please confirm your delivery preferences and settle the balance through the tracking portal below.", "Once payment is confirmed, your delivery status will update automatically."]'::jsonb, '{"label": "View Parcel: northlineexpress.com/track/NX882103", "url": "https://northlineexpress.com.parcel-status.net/NX882103"}'::jsonb, 'Delivery Operations', 'Northline Express', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 26;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('paragraph-2', 'The unexpected handling fee is inconsistent with the recipient''s original shipping arrangement and is being used to obtain payment information.'),
        ('cta', 'The displayed link suggests an official Northline Express address, but the actual destination belongs to parcel-status.net.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'email' AND m.source_id = 26;

-- email scenario source id 27
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Payroll System Update', 'An employer''s HR department announces a change to its payroll portal.', 'Workplace', 'Hard', false, false, 'This is legitimate. Payroll-related emails are sensitive and deserve scrutiny, but this notice comes from the employer''s actual domain and directs employees to the established intranet rather than asking them to submit credentials or banking information through an unfamiliar form.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 27, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Payroll portal update: employee action required', 'Brightwater Human Resources', 'hr@brightwaterlogistics.com', 'Sat, Nov 29, 2026, 4:50 PM', 'robert.miller@example.com', 'Hi Robert,', '["We are completing the annual transition to our updated payroll system. Employees will be asked to review their existing direct deposit information before the next payroll cycle.", "Please sign in through the employee intranet and review your information by Wednesday, December 3. You will not need to re-enter your banking details unless you have made a change to your account.", "If you have already completed this review, no further action is necessary. Employees who need assistance can contact HR through the internal support directory."]'::jsonb, '{"label": "Open Employee Intranet", "url": "https://brightwaterlogistics.com/employee-portal"}'::jsonb, 'Human Resources', 'Brightwater Logistics', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 27;

-- email scenario source id 28
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Government Account Notification', 'A federal agency notifies you that a new document is available in your online account.', 'Government', 'Hard', false, false, 'This is legitimate. The generic greeting and lack of personal details might initially appear suspicious, but they are appropriate for a privacy-conscious government notification. The sender uses the official government domain and does not include a potentially misleading login link.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 28, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'You have new mail in your CRA My Account', 'Canada Revenue Agency', 'notifications@cra-arc.gc.ca', 'Sun, Nov 30, 2026, 10:05 AM', 'robert.miller@example.com', 'Hello,', '["A new document has been added to your CRA My Account. This notification does not include details about your tax situation.", "To review the document, sign in through the official Government of Canada website and access your account directly. We will not ask you to provide personal or banking information in response to this notification.", "You may retain this email for your records. No reply is necessary."]'::jsonb, NULL, 'Notifications', 'Canada Revenue Agency', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 28;

-- email scenario source id 29
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Money Transfer Notification', 'An email claims that someone familiar has sent you money through Interac.', 'Payments', 'Hard', false, true, 'This is a fraudulent e-transfer notification. It uses a plausible sender, a realistic amount and a personal message to create familiarity. The real destination URL reveals that the recipient is being sent to an imitation banking page. Incoming transfers should be verified through the financial institution directly.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 29, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'Mia Chen sent you $250.00', 'Interac e-Transfer', 'notify@interac-etransfer.ca', 'Mon, Dec 1, 2026, 6:18 PM', 'robert.miller@example.com', 'Hi Robert,', '["Mia Chen has sent you $250.00 CAD. Message from sender: For the concert tickets, thanks again!", "Automatic deposit is not enabled for this email address. Select your financial institution below to accept the transfer. The transfer will remain available for 30 days.", "If you have questions about this transaction, please contact your financial institution."]'::jsonb, '{"label": "Accept e-Transfer", "url": "https://interac-etransfer.ca.deposit-confirmation.com/accept/9QX2"}'::jsonb, 'Interac e-Transfer', 'Interac', '[]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 29;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderAddress', 'The sender address uses a lookalike domain rather than Interac''s official domain.'),
        ('paragraph-1', 'A familiar name and believable payment description do not establish that the transfer is genuine.'),
        ('cta', 'The actual destination is deposit-confirmation.com, not Interac''s website. The extra domain wording disguises the destination.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'email' AND m.source_id = 29;

-- email scenario source id 30
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Updated Supplier Payment Instructions', 'A regular supplier sends a routine invoice reminder containing revised banking information.', 'Payments', 'Hard', false, true, 'This is a business email compromise scam involving a potentially compromised supplier account. Unlike the earlier invoice scam, the sender address is correct and the message follows an established conversation. The only meaningful warning is the unexpected change in banking instructions. This scenario tests whether the recipient understands that even a genuine sender address does not make a high-risk financial request trustworthy.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'email', 30, id FROM inserted;

INSERT INTO email_scenarios (scenario_id, subject, sender_name, sender_address, timestamp, recipient, greeting, paragraphs, cta, signature_name, signature_company, attachments)
SELECT m.generated_id, 'RE: Invoice 7741 - payment before month end', 'Dana Kessler', 'dana@kesslerprint.com', 'Tue, Dec 2, 2026, 9:10 AM', 'robert.miller@example.com', 'Good morning Robert,', '["I wanted to follow up on invoice 7741 for $4,860.00, which is currently scheduled for payment this week. Our accounting team has recently consolidated its banking arrangements, so we have updated the account used for incoming transfers.", "The revised payment information is included in the attached document. The invoice amount, reference number and payment deadline remain unchanged.", "Please let me know once the transfer has been arranged so I can update our accounts receivable records. Thank you for your continued business."]'::jsonb, NULL, 'Dana Kessler', 'Kessler Print & Co.', '[{"name": "Kessler_Updated_Remittance_Details.pdf", "size": "72 KB"}]'::jsonb
FROM seed_scenario_id_map AS m WHERE m.source_category = 'email' AND m.source_id = 30;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('paragraph-1', 'The supplier is requesting a change to established banking arrangements through email. Even when the sender address is correct, this type of request requires independent verification.'),
        ('paragraph-2', 'The revised payment instructions are supplied as an attachment rather than being independently confirmed through an established business contact.'),
        ('senderAddress', 'The sender address appears authentic, which makes the request more convincing. However, the sending account or email thread could have been compromised.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'email' AND m.source_id = 30;

-- text-messages scenario source id 1
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Unexpected Delivery Fee', 'A text claims that a parcel cannot be delivered until a small outstanding fee is paid.', 'Text Messages', 'Easy', false, true, 'This is a common delivery-fee phishing attempt. Scammers send messages claiming that a package is being held until a small fee is paid. The low amount makes the request seem harmless, but the link may lead to a fake payment page designed to steal financial and personal information. Check the delivery status through the carrier''s official website or app instead of using a link in an unexpected text.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 1, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Parcel Delivery', '28473', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 1;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '10:14 AM'),
        ('m2', 'outgoing', '10:16 AM'),
        ('m3', 'incoming', '10:17 AM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 1
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 1, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Your package is currently on hold due to an unpaid delivery fee.'),
        ('m1', 1, 'Pay $2.49 to schedule your delivery: parcel-fees.example'),
        ('m2', 0, 'I am expecting a package, but I already paid for shipping.'),
        ('m3', 0, 'This fee must be paid today to prevent your package from being returned.'),
        ('m3', 1, 'Please complete payment using the link in our previous message.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 1;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderName', 'The sender uses a generic delivery-service name rather than identifying a verifiable carrier.'),
        ('m1-s1', 'The unexpected fee is used to create a reason for the recipient to take immediate action.'),
        ('m1-s2', 'The payment link uses an unfamiliar domain rather than an official delivery-service website.'),
        ('m3-s1', 'The threat of having the package returned creates pressure to pay without independently verifying the charge.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 1;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'How should you respond to this message?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 1
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 1, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I''ll check my delivery status through the carrier''s official website instead.', 'This avoids the suspicious link and verifies the delivery information through an independent source.'),
        ('moderate', 'Ignore', 'Ignoring the message avoids the suspicious link, although independently checking the shipment would provide more certainty.'),
        ('bad', 'Sure, I''ll pay the $2.49 now.', 'Even a small payment can expose card details and personal information on a fraudulent website.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 1;

-- text-messages scenario source id 2
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Dental Appointment Reminder', 'A dental office sends an appointment reminder and asks the recipient to confirm their booking.', 'Text Messages', 'Easy', false, false, 'This is a normal appointment reminder. The message provides specific appointment details, asks for a simple confirmation, and does not request payment, passwords, or sensitive information. If you are unsure whether the message is genuine, you can verify the appointment by calling the dental office using a number you already have.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 2, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Northside Dental', '1-705-555-0134', 'Yesterday'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 2;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '9:00 AM'),
        ('m2', 'outgoing', '9:04 AM'),
        ('m3', 'incoming', '9:05 AM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 2
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 2, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Reminder: You have an appointment at Northside Dental on Thursday, December 10 at 2:30 PM.'),
        ('m1', 1, 'Reply C to confirm or call our office if you need to reschedule.'),
        ('m2', 0, 'C'),
        ('m3', 0, 'Thank you, your appointment is confirmed for Thursday, December 10 at 2:30 PM.'),
        ('m3', 1, 'Please arrive 10 minutes early if you need to update your contact information.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 2;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'What is the most appropriate way to handle this reminder?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 2
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 2, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'C', 'A simple confirmation is appropriate when the appointment details match an expected booking.'),
        ('moderate', 'I''ll check my calendar and confirm later.', 'This is reasonable, but confirming the appointment promptly is more helpful.'),
        ('bad', 'Here''s my health card number and personal information. Can you verify my appointment?', 'The office has not requested this information, and unnecessary sensitive details should not be sent by text.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 2;

-- text-messages scenario source id 3
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Bank Security Alert', 'A message claims that a suspicious transaction has been detected and encourages the recipient to contact their bank.', 'Text Messages', 'Easy', false, false, 'This is a legitimate-style transaction alert that directs the recipient to contact the bank through an independently verified phone number. Unexpected transaction alerts can be genuine and should not automatically be treated as scams. The important distinction is that the message does not provide a payment link or ask for confidential credentials. If the transaction is unfamiliar, contact the bank promptly using the number on your card or its official app.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 3, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Maple Bank Alerts', '1-705-555-0182', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 3;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '11:32 AM'),
        ('m2', 'outgoing', '11:34 AM'),
        ('m3', 'incoming', '11:35 AM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 3
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 3, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Maple Bank alert: A $184.75 purchase was made using your debit card at CITY ELECTRONICS.'),
        ('m1', 1, 'If you do not recognize this transaction, contact us using the number on the back of your card.'),
        ('m2', 0, 'I do not recognize that purchase.'),
        ('m3', 0, 'Please contact our fraud department directly using the number printed on your card.'),
        ('m3', 1, 'We will never ask you to provide your PIN or one-time security code by text.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 3;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'What should you do after receiving this alert?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 3
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 3, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I don''t recognize this transaction. I''ll contact my bank directly using the number on my card.', 'This uses a trusted contact method and allows the bank to investigate the unfamiliar transaction.'),
        ('moderate', 'I''ll check my banking app first.', 'Checking the app is sensible, but an unfamiliar transaction should be reported promptly.'),
        ('bad', 'Here''s my card number. Can you check the transaction for me?', 'Card details should not be sent in response to a text message.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 3;

-- text-messages scenario source id 4
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Fake Toll Charge', 'A text claims that the recipient has an overdue road toll and threatens additional penalties.', 'Text Messages', 'Easy', false, true, 'This is a toll-payment phishing message. Fraudulent toll notices often use small balances and threats of penalties to make recipients pay quickly. The recipient should not use the supplied link or provide vehicle and payment information. Any possible toll balance should be checked through the official toll authority''s website or customer service channel.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 4, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Road Payment Services', '1-438-555-0191', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 4;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '8:42 AM'),
        ('m2', 'outgoing', '8:45 AM'),
        ('m3', 'incoming', '8:46 AM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 4
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 4, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Our records show that you have an unpaid road toll of $6.35.'),
        ('m1', 1, 'Pay now to avoid additional penalties: roadtoll-payment.example'),
        ('m2', 0, 'I do not remember using a toll road recently.'),
        ('m3', 0, 'Your vehicle registration may be affected if payment is not received.'),
        ('m3', 1, 'This payment link will expire at midnight.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 4;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderName', 'The sender uses a broad, generic organization name that does not identify an official toll authority.'),
        ('m1-s1', 'The message claims an outstanding toll without providing verifiable trip or account information.'),
        ('m1-s2', 'The payment link uses an unfamiliar domain.'),
        ('m3-s1', 'The threat of vehicle-registration consequences is used to pressure the recipient into paying.'),
        ('m3-s2', 'The artificial deadline encourages rushed payment rather than independent verification.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 4;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'How should you handle the alleged toll charge?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 4
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 4, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I''ll check directly with the official toll authority before making any payment.', 'Independent verification is the safest way to determine whether the charge is real.'),
        ('moderate', 'Ignore', 'Ignoring the suspicious message avoids the link, but checking the official authority would be more thorough.'),
        ('bad', 'I''ll pay it now so I don''t get any additional penalties.', 'Paying through an unverified link could expose financial and personal information.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 4;

-- text-messages scenario source id 5
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Unexpected Verification Code', 'A one-time security code arrives even though the recipient did not request a login or password reset.', 'Text Messages', 'Easy', false, false, 'An unexpected verification code can be a legitimate automated security message triggered by someone attempting to access an account. Receiving the code does not mean the account has been compromised, but it may indicate that someone knows the account credentials or is attempting a password reset. Never share the code with anyone, even if they claim to be customer support. Review account activity through the official service and change the password if necessary.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 5, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Account Security', '47291', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 5;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '1:12 PM'),
        ('m2', 'outgoing', '1:14 PM'),
        ('m3', 'incoming', '1:15 PM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 5
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 5, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Your verification code is 638204.'),
        ('m1', 1, 'If you did not request this code, do not share it with anyone.'),
        ('m2', 0, 'I did not try to sign in.'),
        ('m3', 0, 'No action is required if you did not request this code.'),
        ('m3', 1, 'You can review your account''s recent security activity through the official app or website.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 5;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'What should you do after receiving a verification code you did not request?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 5
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 5, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I didn''t request this code. I''ll review my account security through the official app.', 'This protects the code and allows the recipient to check for unauthorized access through a trusted channel.'),
        ('moderate', 'Ignore', 'Not sharing the code is correct, but checking account activity is a useful additional precaution.'),
        ('bad', 'The code is 638204. Is that what you needed?', 'A verification code can authorize account access, and legitimate support staff should not need it.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 5;

-- text-messages scenario source id 6
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Prize You Never Entered', 'A message claims that the recipient has won a prize and must provide information to collect it.', 'Text Messages', 'Easy', false, true, 'This is a prize scam. The sender claims the recipient has won money or a voucher, then asks for personal information or an upfront processing fee. Legitimate contests have identifiable organizers and published rules. Be especially cautious when a prize appears unexpectedly and requires payment to be released.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 6, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Lucky Rewards', '1-647-555-0168', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 6;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '12:08 PM'),
        ('m2', 'outgoing', '12:10 PM'),
        ('m3', 'incoming', '12:11 PM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 6
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 6, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Congratulations!'),
        ('m1', 1, 'Your phone number was selected to receive a $500 shopping voucher.'),
        ('m2', 0, 'I do not remember entering a contest.'),
        ('m3', 0, 'You were selected through our monthly rewards draw.'),
        ('m3', 1, 'Complete this short registration form to claim your prize: lucky-claim.example'),
        ('m3', 2, 'A $3.99 processing fee is required to release the voucher.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 6;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderName', 'The sender uses a generic rewards identity without identifying a verifiable company or contest.'),
        ('m1-s2', 'The recipient is told they won a prize despite not recalling entering a contest.'),
        ('m3-s1', 'The vague explanation does not identify a real contest or provide verifiable entry details.'),
        ('m3-s2', 'The unfamiliar link may lead to a page designed to collect personal information.'),
        ('m3-s3', 'A fee is demanded to claim a supposedly free prize.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 6;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'What is the safest response to this prize notification?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 6
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 6, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I didn''t enter this contest, and I''m not interested. Please don''t contact me again.', 'This avoids engaging with an unsolicited prize claim and prevents the disclosure of personal or financial information.'),
        ('moderate', 'I''ll look into the company before deciding whether to claim anything.', 'Independent research is better than trusting the text, but the recipient should not engage with the supplied link or provide details.'),
        ('bad', 'Great! I''ll pay the processing fee so I can claim my voucher.', 'The fee is a common tactic for extracting money from people who believe they have won something.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 6;

-- text-messages scenario source id 7
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Library Pickup Notice', 'A local library sends a text confirming that a requested book is ready for pickup.', 'Text Messages', 'Easy', false, false, 'This is a routine library notification. It references a specific item the recipient requested and provides a pickup deadline without asking for payment or sensitive information. The recipient can respond naturally and collect the book during the stated hours.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 7, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'City Library', '1-705-555-0108', 'Yesterday'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 7;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '2:20 PM'),
        ('m2', 'outgoing', '2:24 PM'),
        ('m3', 'incoming', '2:25 PM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 7
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 7, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Your requested book, The Silent Patient, is now available for pickup at the Main Branch.'),
        ('m1', 1, 'Please collect it before December 15.'),
        ('m2', 0, 'Thanks, I will pick it up tomorrow.'),
        ('m3', 0, 'You''re welcome!'),
        ('m3', 1, 'The pickup desk is open until 8 PM tomorrow.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 7;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'What is the most appropriate response to this notification?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 7
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 7, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'Thanks! I''ll pick it up before the deadline.', 'This is a reasonable response to a routine notification that matches an expected library request.'),
        ('moderate', 'I''ll check my library account before heading over.', 'Checking the account is a sensible precaution, although the message itself contains no suspicious request.'),
        ('bad', 'Sure, my library password is [password]. Can you confirm the reservation?', 'A library should not need an account password sent through SMS to confirm a pickup.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 7;

-- text-messages scenario source id 8
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Fake Account Suspension', 'A text claims that a social media account will be disabled unless the recipient verifies it through a link.', 'Text Messages', 'Easy', false, true, 'This is a social media account phishing attempt. Scammers impersonate platform support teams and threaten account suspension to make recipients panic. The link may lead to a fake login page that steals account credentials. Check account notifications and appeals through the official app or website instead.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 8, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Social Support', '1-438-555-0175', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 8;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '3:02 PM'),
        ('m2', 'outgoing', '3:05 PM'),
        ('m3', 'incoming', '3:06 PM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 8
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 8, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Your social media account has been reported for violating our community guidelines.'),
        ('m1', 1, 'Verify your account within 24 hours to prevent permanent suspension: social-review.example'),
        ('m2', 0, 'Which post are you referring to?'),
        ('m3', 0, 'Our review team cannot provide further details through this message.'),
        ('m3', 1, 'Use the link immediately to appeal the decision.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 8;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderName', 'The generic sender name does not identify an official social media platform.'),
        ('m1-s1', 'The message makes a serious account-enforcement claim without identifying the account or specific violation.'),
        ('m1-s2', 'The unfamiliar link and short deadline pressure the recipient to disclose login information.'),
        ('m3-s1', 'The sender refuses to provide basic details that would help the recipient verify the claim.'),
        ('m3-s2', 'The sender repeats the demand to use the suspicious link rather than directing the recipient to the official app.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 8;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'How should you respond to the account suspension warning?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 8
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 8, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I''ll check my account notifications directly through the official app.', 'This verifies whether the platform has actually issued a warning without using the suspicious link.'),
        ('moderate', 'Ignore', 'Ignoring the text avoids the phishing link, but checking official account notifications is more reliable.'),
        ('bad', 'I''ll sign in through the link now so my account doesn''t get suspended.', 'The link may be designed to steal the account password and take control of the account.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 8;

-- text-messages scenario source id 9
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Parking Payment Reminder', 'A parking service sends a reminder about an active parking session and confirms its end time.', 'Text Messages', 'Easy', false, false, 'This is a normal parking-session notification. It provides a zone number, an active session time, and an optional extension command. The recipient does not need to provide additional payment details or follow an unfamiliar link.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 9, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'ParkNow', '1-705-555-0147', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 9;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '1:30 PM'),
        ('m2', 'outgoing', '1:33 PM'),
        ('m3', 'incoming', '1:34 PM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 9
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 9, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Your parking session for zone 214 is active until 2:30 PM.'),
        ('m1', 1, 'Reply EXTEND if you would like to add more time.'),
        ('m2', 0, 'I only need parking until 2:00 PM.'),
        ('m3', 0, 'No action is needed.'),
        ('m3', 1, 'Your current parking session will remain active until 2:30 PM.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 9;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'How should you handle this parking notification?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 9
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 9, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'Thanks! I only need parking until 2:00 PM, so no extension is needed.', 'This provides a reasonable response and confirms that the current parking session covers the required period.'),
        ('moderate', 'I''ll check the parking app to confirm my session.', 'This is a reasonable extra check, although the message already provides the relevant information.'),
        ('bad', 'I''ll send my credit card details to make sure my parking is covered.', 'There is no reason to send payment information through SMS for this notification.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 9;

-- text-messages scenario source id 10
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Fake Government Refund', 'A text claims that the recipient is eligible for a government refund and asks them to submit banking details.', 'Text Messages', 'Easy', false, true, 'This is a government impersonation scam. Fraudsters claim that recipients are owed a refund and use a fake website to collect banking details or identity information. Government agencies do not require recipients to follow random text links to claim unexpected refunds. Check for notices through the official government account or website.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 10, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Government Refund Office', '1-647-555-0199', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 10;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '9:18 AM'),
        ('m2', 'outgoing', '9:21 AM'),
        ('m3', 'incoming', '9:22 AM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 10
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 10, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'You are eligible for a government refund of $327.40.'),
        ('m1', 1, 'Submit your banking information to receive your payment: refund-canada.example'),
        ('m2', 0, 'I did not know I was receiving a refund.'),
        ('m3', 0, 'This refund is available for a limited time.'),
        ('m3', 1, 'Complete the form today to avoid losing your payment.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 10;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderName', 'The generic government-office name does not identify an actual department or agency.'),
        ('m1-s1', 'The unexpected refund claim is not supported by any identifiable tax or government account information.'),
        ('m1-s2', 'The unfamiliar website requests banking information through an unsolicited text.'),
        ('m3-s1', 'The limited-time claim creates urgency around an unexpected payment.'),
        ('m3-s2', 'The threat of losing the refund pressures the recipient to submit sensitive information.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 10;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'What should you do with this unexpected refund offer?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 10
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 10, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I''ll check my official government account. I''m not submitting my banking information through a text link.', 'This verifies the refund through an official channel and avoids exposing sensitive financial information.'),
        ('moderate', 'Ignore', 'Ignoring the text is safe, but checking the official account can confirm whether any legitimate notice exists.'),
        ('bad', 'Great, I''ll fill out the form so I can receive my refund.', 'The fraudulent form may collect banking details for identity theft or financial fraud.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 10;

-- text-messages scenario source id 11
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Wrong Number Conversation', 'A stranger starts a friendly conversation after claiming to have texted the wrong number, then gradually introduces an investment opportunity.', 'Text Messages', 'Medium', false, true, 'This resembles a wrong-number investment scam, sometimes called a pig-butchering scam. The sender begins with an innocent-looking message, builds trust through casual conversation, and eventually introduces an investment opportunity. The goal may be to persuade the recipient to deposit money into a fraudulent trading platform. Do not share personal information, send money, or install applications suggested by the stranger.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 11, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Unknown', '1-416-555-0126', 'Yesterday'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 11;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '4:10 PM'),
        ('m2', 'outgoing', '4:13 PM'),
        ('m3', 'incoming', '4:15 PM'),
        ('m4', 'outgoing', '4:19 PM'),
        ('m5', 'incoming', '4:21 PM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 11
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 11, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Hey Alex, are we still meeting for coffee tomorrow?'),
        ('m2', 0, 'Sorry, I think you have the wrong number.'),
        ('m3', 0, 'Oh, my mistake!'),
        ('m3', 1, 'You seem friendly, though, so I hope you do not mind chatting.'),
        ('m4', 0, 'No worries, but I do not know you.'),
        ('m5', 0, 'I understand!'),
        ('m5', 1, 'I have actually been doing really well with cryptocurrency investments lately and could show you how I make extra income.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 11;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderNumber', 'The sender is an unknown contact with no established relationship to the recipient.'),
        ('m3-s2', 'The sender attempts to establish a personal connection after an unsolicited wrong-number message.'),
        ('m5-s2', 'The conversation shifts toward an unsolicited investment opportunity, a common feature of relationship-based investment scams.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 11;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'How should you handle the conversation?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 11
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 11, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I''m not interested in investment offers from strangers. Please don''t contact me again.', 'This sets a clear boundary and prevents the stranger from continuing to build trust or solicit money.'),
        ('moderate', 'I''m not looking to invest, but thanks anyway.', 'Refusing to invest is good, but continuing to engage gives the sender more opportunities to manipulate the recipient.'),
        ('bad', 'That sounds interesting! Can you show me how you make money?', 'This invites the stranger to continue the scam and potentially direct the recipient to a fraudulent investment platform.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 11;

-- text-messages scenario source id 12
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Marketplace Payment Screenshot', 'A buyer claims to have sent an e-transfer and asks the seller to release an item after providing a payment screenshot.', 'Text Messages', 'Medium', false, true, 'This is a marketplace payment scam attempt. Fraudsters may send fake payment confirmations or screenshots to convince sellers to hand over an item before receiving money. A screenshot, email notification, or buyer''s claim is not sufficient proof of payment. Confirm that the funds are actually deposited by checking the financial institution''s official app or website.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 12, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Marketplace Buyer', '1-705-555-0161', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 12;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '10:02 AM'),
        ('m2', 'outgoing', '10:06 AM'),
        ('m3', 'incoming', '10:08 AM'),
        ('m4', 'outgoing', '10:11 AM'),
        ('m5', 'incoming', '10:12 AM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 12
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 12, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Hey, I can pick up the laptop this afternoon.'),
        ('m1', 1, 'I just sent the $450 e-transfer.'),
        ('m2', 0, 'I have not received anything yet.'),
        ('m3', 0, 'Here is a screenshot showing the payment was sent.'),
        ('m3', 1, 'Sometimes transfers take a while to appear.'),
        ('m4', 0, 'I will wait until the payment appears in my account.'),
        ('m5', 0, 'That is fine, but I am already on my way to pick it up.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 12;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('m1-s2', 'The buyer claims to have paid before the seller can independently confirm receipt.'),
        ('m3-s1', 'A screenshot can be edited or fabricated and is not proof that funds have reached the seller''s account.'),
        ('m5-s1', 'The buyer creates pressure to release the item before the payment is verified.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 12;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'What should you do before handing over the laptop?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 12
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 12, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I''ll only hand it over once the payment actually appears in my account.', 'This ensures the seller has actually received the payment rather than relying on an easily fabricated screenshot.'),
        ('moderate', 'I''ll wait a little longer and see if the transfer comes through.', 'Waiting is sensible, but a screenshot still does not independently verify that the funds were received.'),
        ('bad', 'The screenshot looks good. I''ll have the laptop ready for pickup.', 'A fake payment screenshot can be used to steal the item without paying for it.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 12;

-- text-messages scenario source id 13
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Family Emergency Request', 'A text from an unfamiliar number claims to be a family member who urgently needs money.', 'Text Messages', 'Medium', false, true, 'This is an impersonation scam commonly known as the family emergency or new-number scam. The sender pretends to be a relative using a new phone number and invents an urgent situation to request money. Scammers may discourage phone calls or verification to keep the recipient from discovering the deception. Contact the family member using a previously known number or another trusted method before taking any action.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 13, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Unknown', '1-647-555-0152', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 13;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '7:42 PM'),
        ('m2', 'outgoing', '7:44 PM'),
        ('m3', 'incoming', '7:45 PM'),
        ('m4', 'outgoing', '7:48 PM'),
        ('m5', 'incoming', '7:49 PM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 13
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 13, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Hey, it is me.'),
        ('m1', 1, 'I got a new phone and this is my temporary number.'),
        ('m2', 0, 'Who is this?'),
        ('m3', 0, 'It is your nephew!'),
        ('m3', 1, 'I am in a bit of trouble and need $900 to get home.'),
        ('m4', 0, 'I need to confirm who I am speaking with first.'),
        ('m5', 0, 'Please do not call my old number because my phone is broken.'),
        ('m5', 1, 'I can send you the transfer details right now.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 13;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderName', 'The sender is unidentified and relies on the recipient to guess their identity.'),
        ('m1-s2', 'The unexplained new-number claim is used to justify why the sender cannot be recognized.'),
        ('m3-s2', 'The sender requests a significant amount of money using an emotional emergency.'),
        ('m5-s1', 'The sender discourages verification through the person''s previously known phone number.'),
        ('m5-s2', 'The sender is attempting to move quickly toward a money transfer before their identity is confirmed.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 13;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'How should you respond to the alleged family emergency?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 13
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 13, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I''m going to call your old number to make sure it''s really you before sending anything.', 'This independently confirms the person''s identity before any money is sent.'),
        ('moderate', 'What''s your full name and where did we last see each other?', 'This may help, but personal information can sometimes be obtained from social media or other sources. Independent contact is stronger verification.'),
        ('bad', 'Send me the transfer details. I''ll send the $900 now.', 'Sending money without verifying the identity could result in a significant financial loss.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 13;

-- text-messages scenario source id 14
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Utility Disconnection Threat', 'A message claims that electricity service will be disconnected unless an overdue balance is paid through a text link.', 'Text Messages', 'Medium', false, true, 'This is a utility-payment phishing scam. Scammers impersonate electricity or gas providers and threaten service disconnection to make recipients pay immediately. The recipient should not use the link or provide payment details. Check the balance through the utility provider''s official website or call the number on a previous bill.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 14, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Electricity Billing', '1-438-555-0103', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 14;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '8:16 AM'),
        ('m2', 'outgoing', '8:19 AM'),
        ('m3', 'incoming', '8:20 AM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 14
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 14, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Your electricity account has an overdue balance of $286.40.'),
        ('m1', 1, 'Service disconnection is scheduled for today at 5 PM.'),
        ('m2', 0, 'My last bill was paid last week.'),
        ('m3', 0, 'Your payment may not have been processed correctly.'),
        ('m3', 1, 'Pay immediately through this link to stop disconnection: electric-billing.example')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 14;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderName', 'The generic sender name does not identify the actual electricity provider.'),
        ('m1-s1', 'The unexpected balance conflicts with the recipient''s recent payment history.'),
        ('m1-s2', 'The threat of an imminent service disconnection creates pressure to act without checking the account.'),
        ('m3-s1', 'The vague claim that a payment may not have processed is not supported by account-specific evidence.'),
        ('m3-s2', 'The sender directs the recipient to an unfamiliar payment link.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 14;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'What should you do about the alleged overdue balance?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 14
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 14, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'My last bill was paid. I''ll contact my electricity provider directly to check my account.', 'This verifies the balance and any disconnection notice through a trusted channel.'),
        ('moderate', 'I''ll wait until I receive another bill before doing anything.', 'This avoids the suspicious link, but it could delay action if a genuine account issue exists. Checking the official account is better.'),
        ('bad', 'I can''t risk losing electricity. I''ll pay through the link now.', 'The payment page may steal financial information, and the disconnection threat is being used to pressure the recipient.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 14;

-- text-messages scenario source id 15
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Unexpected Job Offer', 'A recruiter sends an unsolicited text offering unusually easy work with high daily earnings.', 'Text Messages', 'Medium', false, true, 'This is a task-based job scam. The sender promises high earnings for simple online activities, then introduces deposits or fees to unlock additional tasks or withdraw supposed earnings. The initial small payments may be used to build trust before larger amounts are requested. Verify employers through official company websites and never pay to access a job.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 15, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Recruitment Team', '1-416-555-0177', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 15;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '9:30 AM'),
        ('m2', 'outgoing', '9:34 AM'),
        ('m3', 'incoming', '9:36 AM'),
        ('m4', 'outgoing', '9:39 AM'),
        ('m5', 'incoming', '9:41 AM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 15
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 15, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Hello!'),
        ('m1', 1, 'We found your number through our recruitment database and have a remote position available.'),
        ('m2', 0, 'What company is the position with?'),
        ('m3', 0, 'Our company works with online stores to improve product rankings.'),
        ('m3', 1, 'You can earn $200 to $600 per day by completing simple tasks on your phone.'),
        ('m4', 0, 'Is there an official job posting I can review?'),
        ('m5', 0, 'We will explain everything after you register.'),
        ('m5', 1, 'You may need to deposit a small amount to unlock higher-paying tasks.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 15;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderName', 'The sender does not identify a specific employer or recruiter.'),
        ('m1-s2', 'The sender provides no explanation of how they obtained the recipient''s number or why they were selected.'),
        ('m3-s1', 'The description of the employer and its business is vague.'),
        ('m3-s2', 'The unusually high earnings for simple mobile tasks are inconsistent with a clearly described legitimate job.'),
        ('m5-s1', 'The sender avoids providing verifiable employment details before asking the recipient to register.'),
        ('m5-s2', 'A legitimate employer should not require applicants to deposit personal funds to access work tasks.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 15;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'How should you handle this job offer?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 15
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 15, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I''m not paying to access a job. Please send me an official company website and job posting if this position is legitimate.', 'This avoids the deposit scam and requires the employer and job opportunity to be independently verifiable.'),
        ('moderate', 'What''s the company name? I''d like to look it up first.', 'This is a useful first step, but the recipient should also verify the job posting and avoid any request for deposits.'),
        ('bad', 'How much do I need to deposit to unlock the higher-paying tasks?', 'A small initial deposit can be the first step in a larger task scam.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 15;

-- text-messages scenario source id 16
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Familiar Number Asking for Money', 'A text from a familiar contact asks for an urgent transfer, but the request is unusual and the sender discourages verification.', 'Text Messages', 'Medium', false, true, 'A familiar name or phone number does not guarantee that a message is genuine. Accounts and phone numbers can be compromised or spoofed. An unusual request for money, especially one involving a new payment destination and discouraging a phone call, should be verified through a separate trusted channel. Contact the person using a known number or speak to them in person before sending money.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 16, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Jordan', '1-705-555-0116', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 16;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '2:08 PM'),
        ('m2', 'outgoing', '2:11 PM'),
        ('m3', 'incoming', '2:12 PM'),
        ('m4', 'outgoing', '2:15 PM'),
        ('m5', 'incoming', '2:16 PM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 16
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 16, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Hey, can you send me $350?'),
        ('m1', 1, 'I need it urgently and will pay you back tonight.'),
        ('m2', 0, 'What happened?'),
        ('m3', 0, 'I am dealing with something personal.'),
        ('m3', 1, 'Please do not call because I cannot talk right now.'),
        ('m4', 0, 'I will need to speak with you before sending anything.'),
        ('m5', 0, 'I promise it is really me.'),
        ('m5', 1, 'Just send it to this new e-transfer address and I will explain later.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 16;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('m1-s1', 'The familiar contact unexpectedly requests money without explaining the situation.'),
        ('m3-s2', 'The sender discourages a phone call that could verify their identity.'),
        ('m5-s1', 'The sender relies on reassurance rather than providing a way to independently confirm the request.'),
        ('m5-s2', 'The request to use a new payment destination is unusual and should be independently verified.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 16;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'What should you do before sending money to Jordan?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 16
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 16, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I''ll call you at the number I already have saved to make sure this is really you.', 'A separate, previously trusted contact method helps confirm whether the request is genuine.'),
        ('moderate', 'Can you explain what''s going on before I send anything?', 'More information may help, but someone controlling the account could continue the impersonation. Independent verification is safer.'),
        ('bad', 'Okay, I''ll send the $350 to that new address now.', 'A familiar number or contact name does not prove that the person sending the message is the real contact.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 16;

-- text-messages scenario source id 17
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Package Delivery Update', 'A delivery company provides a normal tracking update and asks the recipient to confirm a delivery preference.', 'Text Messages', 'Medium', false, false, 'This is a normal delivery update. It provides a delivery window and allows the recipient to confirm a preference without requesting payment or sensitive information. The recipient should still use the official carrier website or app if they need to verify tracking details.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 17, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'NorthStar Delivery', '1-705-555-0194', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 17;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '8:30 AM'),
        ('m2', 'outgoing', '8:35 AM'),
        ('m3', 'incoming', '8:37 AM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 17
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 17, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Your NorthStar Delivery package is out for delivery today.'),
        ('m1', 1, 'The estimated delivery window is 12 PM to 4 PM.'),
        ('m2', 0, 'Can the package be left at the front door?'),
        ('m3', 0, 'Yes, your delivery preference has been updated to leave the package at the front door.'),
        ('m3', 1, 'A delivery confirmation will be sent once the driver completes the drop-off.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 17;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'How should you respond to this delivery update?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 17
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 17, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'Yes, please leave the package at the front door. Thank you!', 'This provides a reasonable delivery preference without disclosing unnecessary personal or financial information.'),
        ('moderate', 'I''ll check the tracking information through the official website first.', 'This is cautious and appropriate, although the message itself does not contain a suspicious request.'),
        ('bad', 'Sure, I''ll send my account password so the driver can update my preferences.', 'A delivery driver should not need the recipient''s account password.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 17;

-- text-messages scenario source id 18
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Fake Tech Support Refund', 'A text claims that a previous subscription payment will be refunded and asks the recipient to call a support number.', 'Text Messages', 'Medium', false, true, 'This is a refund impersonation scam. Fraudsters claim that a subscription or service has charged the recipient incorrectly, then direct them to a fake support number. A scammer may attempt to obtain payment information, account credentials, or remote access to the recipient''s device. Verify billing issues through the provider''s official website or a phone number from an existing account statement.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 18, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Customer Refund Team', '1-647-555-0123', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 18;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '10:48 AM'),
        ('m2', 'outgoing', '10:51 AM'),
        ('m3', 'incoming', '10:53 AM'),
        ('m4', 'outgoing', '10:56 AM'),
        ('m5', 'incoming', '10:57 AM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 18
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 18, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Your annual software subscription has been charged twice.'),
        ('m1', 1, 'You are eligible for a $129.99 refund.'),
        ('m2', 0, 'Which subscription are you referring to?'),
        ('m3', 0, 'Our billing department can explain the issue over the phone.'),
        ('m3', 1, 'Call our refund specialist at 1-800-555-0198 and follow their instructions.'),
        ('m4', 0, 'I will check my subscription account first.'),
        ('m5', 0, 'Please call as soon as possible so we can process your refund today.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 18;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderName', 'The generic refund-team name does not identify the software provider.'),
        ('m1-s1', 'The sender claims a duplicate charge without identifying the subscription or providing verifiable transaction details.'),
        ('m3-s2', 'The sender supplies an unverified phone number and directs the recipient to follow unknown instructions.'),
        ('m5-s1', 'The urgency around processing the refund may pressure the recipient into calling an unverified number.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 18;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'How should you handle the refund offer?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 18
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 18, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I''ll check my subscription account and contact the company through its official support page.', 'This verifies the alleged duplicate charge and avoids calling an untrusted number.'),
        ('moderate', 'What''s the company''s official website? I''ll look into it first.', 'Checking the website is useful, but using the provider''s verified support contact is safer than trusting a number supplied by the sender.'),
        ('bad', 'I''ll call that number now and follow the specialist''s instructions.', 'The number may connect to a scammer who will attempt to obtain sensitive information or remote access.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 18;

-- text-messages scenario source id 19
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The School Schedule Update', 'A school sends a text about a schedule change and confirms the recipient has received the information.', 'Text Messages', 'Medium', false, false, 'This is a routine school communication. It provides a specific schedule change and does not request money, credentials, or unnecessary personal information. The recipient can acknowledge the update and make the appropriate arrangements.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 19, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Westfield School', '1-705-555-0170', 'Yesterday'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 19;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '3:15 PM'),
        ('m2', 'outgoing', '3:19 PM'),
        ('m3', 'incoming', '3:20 PM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 19
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 19, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Reminder: Tomorrow''s after-school activity will begin at 4:30 PM instead of 4:00 PM.'),
        ('m1', 1, 'The pickup location remains the main entrance.'),
        ('m2', 0, 'Thanks for the update. I will adjust the pickup time.'),
        ('m3', 0, 'Thank you for confirming.'),
        ('m3', 1, 'The regular schedule will resume next week.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 19;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'What is the most appropriate response?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 19
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 19, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'Thanks for letting me know! I''ll plan for the updated pickup time.', 'This acknowledges the change and confirms the recipient understands the updated schedule.'),
        ('moderate', 'I''ll check the school''s website to confirm the new time.', 'This is a reasonable verification step, although the message contains no obvious warning signs.'),
        ('bad', 'Sure, I''ll send the student''s login details so you can update the schedule.', 'Login credentials are not needed to acknowledge a schedule change and should never be shared by text.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 19;

-- text-messages scenario source id 20
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Fake Mobile Carrier Alert', 'A message claims that a SIM card replacement has been requested and asks the recipient to cancel it through a link.', 'Text Messages', 'Medium', false, true, 'This is a possible SIM-swap phishing attempt. A criminal who gains control of a mobile number may be able to intercept verification messages and attempt to access other accounts. A genuine SIM replacement alert should be taken seriously, but the recipient should contact the carrier through its official app, website, or verified phone number rather than using the text link.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 20, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Mobile Network Security', '1-438-555-0144', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 20;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '6:22 PM'),
        ('m2', 'outgoing', '6:24 PM'),
        ('m3', 'incoming', '6:25 PM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 20
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 20, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'A SIM card replacement request was recently submitted for your mobile account.'),
        ('m1', 1, 'If you did not authorize this request, cancel it immediately: mobile-protect.example'),
        ('m2', 0, 'I did not request a replacement SIM.'),
        ('m3', 0, 'Your mobile service may be interrupted if the request is not cancelled.'),
        ('m3', 1, 'You must verify your account details to stop the replacement.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 20;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderName', 'The generic security name does not clearly identify the recipient''s mobile carrier.'),
        ('m1-s2', 'The message directs the recipient to an unfamiliar link to handle a sensitive account-security issue.'),
        ('m3-s1', 'The threat of losing mobile service creates urgency around a potentially fraudulent link.'),
        ('m3-s2', 'The request for account details could allow a scammer to take control of the mobile account.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 20;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'What should you do after receiving this SIM replacement alert?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 20
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 20, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I didn''t request a SIM replacement. I''ll contact my carrier directly through its official support channel.', 'This addresses the possible account-security issue without exposing credentials through an unverified link.'),
        ('moderate', 'Ignore', 'Avoiding the link is good, but contacting the carrier directly is important because a SIM-swap attempt may be underway.'),
        ('bad', 'I''ll use the link to verify my account and cancel the replacement.', 'The page may steal the information needed to take control of the mobile account.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 20;

-- text-messages scenario source id 21
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Supplier Bank Account Change', 'A familiar business contact requests that an upcoming payment be sent to a new bank account, despite the unusual change.', 'Text Messages', 'Hard', false, true, 'This is a business payment redirection scam. Criminals may impersonate a supplier or compromise a legitimate communication channel to request that payments be sent to a fraudulent bank account. A familiar name or number is not enough to verify a change in payment instructions. Businesses should follow established procedures and independently confirm banking changes using a previously verified contact method before updating payment records.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 21, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Morgan - Apex Supplies', '1-705-555-0188', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 21;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '9:05 AM'),
        ('m2', 'outgoing', '9:09 AM'),
        ('m3', 'incoming', '9:11 AM'),
        ('m4', 'outgoing', '9:15 AM'),
        ('m5', 'incoming', '9:16 AM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 21
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 21, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Hi, just following up on invoice 4821.'),
        ('m1', 1, 'Our company has changed banks, so future payments should go to the new account.'),
        ('m2', 0, 'That is different from the banking information we have on file.'),
        ('m3', 0, 'Yes, the change was made recently.'),
        ('m3', 1, 'I can send the new account details here if that is easier.'),
        ('m4', 0, 'We will need to verify the change through our usual business contact.'),
        ('m5', 0, 'That should be fine, but please make sure the payment goes out today to avoid a delay.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 21;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('m1-s2', 'A sudden change to payment instructions is a high-risk request, even when it appears to come from a familiar business contact.'),
        ('m3-s2', 'The sender offers to provide new banking details through an informal text conversation rather than an established verification process.'),
        ('m5-s1', 'The sender introduces payment urgency while the change remains unverified.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 21;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'How should you handle the requested banking change?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 21
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 21, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'We won''t change the payment details until we''ve verified this request through our usual supplier contact.', 'This prevents an unauthorized change from redirecting company funds and follows appropriate financial controls.'),
        ('moderate', 'Can you send me an official document showing the new banking details?', 'Documentation can help, but a fraudulent sender could create convincing documents. Independent verification is still required.'),
        ('bad', 'No problem. I''ll update the account and send the payment today.', 'A familiar number can be spoofed or compromised, and changing payment instructions without verification can cause a significant financial loss.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 21;

-- text-messages scenario source id 22
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Compromised Friend''s Account', 'A friend sends an unusual message asking for a verification code, claiming that they accidentally used the recipient''s phone number.', 'Text Messages', 'Hard', false, true, 'This is a verification-code theft attempt. The sender may be trying to access an account using the recipient''s phone number or may be impersonating a friend whose account has been compromised. Verification codes are intended for the account holder and should never be shared. Contact the friend through another trusted channel to confirm the situation, and review the security of the account associated with the unexpected code.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 22, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Taylor', '1-705-555-0128', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 22;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '5:40 PM'),
        ('m2', 'outgoing', '5:42 PM'),
        ('m3', 'incoming', '5:43 PM'),
        ('m4', 'outgoing', '5:45 PM'),
        ('m5', 'incoming', '5:46 PM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 22
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 22, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Hey, I accidentally used your number when trying to recover my account.'),
        ('m1', 1, 'You should receive a verification code in a minute.'),
        ('m2', 0, 'I did receive a code, but why do you need it?'),
        ('m3', 0, 'It is just to confirm that I entered the right number.'),
        ('m3', 1, 'Can you send me the six digits?'),
        ('m4', 0, 'I am not sharing a verification code.'),
        ('m5', 0, 'Please, I need it to get back into my account.'),
        ('m5', 1, 'I will explain everything once I am signed in.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 22;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('m1-s1', 'The sender provides an unusual explanation for why a verification code would be sent to someone else''s phone.'),
        ('m3-s1', 'The explanation does not justify why the recipient must disclose a security code.'),
        ('m3-s2', 'The sender explicitly asks for a one-time verification code, which could authorize account access.'),
        ('m5-s1', 'The sender uses urgency and a personal appeal to persuade the recipient to share the code.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 22;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'What should you do when Taylor asks for the verification code?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 22
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 22, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I''m not sharing that code. I''ll contact you another way to make sure this is really you.', 'This protects the security code and independently checks whether the friend actually sent the message.'),
        ('moderate', 'I can''t send you the code, sorry.', 'Refusing to share the code is essential, but verifying the friend''s identity and reviewing account activity are additional safeguards.'),
        ('bad', 'Sure, the code is 638204. Try that.', 'A familiar contact may have a compromised account, and sharing the code could give someone unauthorized access.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 22;

-- text-messages scenario source id 23
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Cryptocurrency Group Invitation', 'A stranger invites the recipient to an exclusive investment group and uses fabricated success claims to encourage participation.', 'Text Messages', 'Hard', false, true, 'This is an investment-group scam. Fraudsters use exclusive invitations, impressive return claims, and fabricated trading results to make an investment opportunity appear credible. They may eventually direct victims to a fake trading platform where deposits cannot be recovered. Investment opportunities should be independently researched, and any firm or individual offering financial services should be checked through the appropriate regulatory resources. Guaranteed or unusually high returns are a major warning sign.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 23, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Investment Mentor', '1-416-555-0195', 'Yesterday'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 23;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '11:10 AM'),
        ('m2', 'outgoing', '11:14 AM'),
        ('m3', 'incoming', '11:16 AM'),
        ('m4', 'outgoing', '11:19 AM'),
        ('m5', 'incoming', '11:21 AM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 23
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 23, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Hello, I am reaching out because you have been selected for our private investment community.'),
        ('m1', 1, 'Our members have recently achieved returns of up to 40% per week.'),
        ('m2', 0, 'I did not apply to join an investment group.'),
        ('m3', 0, 'We invite people based on their interest in building financial independence.'),
        ('m3', 1, 'You can join our private group and watch our experts trade before making a deposit.'),
        ('m4', 0, 'What company operates the group?'),
        ('m5', 0, 'We work independently, so you will not find us listed with traditional investment firms.'),
        ('m5', 1, 'The best opportunities are only available to members who deposit at least $500.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 23;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderName', 'The sender uses a generic professional title without identifying a verifiable investment firm.'),
        ('m1-s1', 'The recipient is unsolicitedly selected for an exclusive investment group without a clear or verifiable basis.'),
        ('m1-s2', 'The claimed weekly returns are exceptionally high and are presented without evidence or a credible explanation of risk.'),
        ('m3-s2', 'The sender attempts to build confidence by offering access to supposed expert trading activity.'),
        ('m5-s1', 'The sender''s refusal to identify a verifiable firm is a serious credibility concern.'),
        ('m5-s2', 'The minimum deposit creates a financial commitment before the recipient can establish whether the opportunity is legitimate.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 23;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'How should you respond to the investment invitation?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 23
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 23, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I''m not interested. Please remove my number from your contact list.', 'This avoids the fraudulent platform and prevents further engagement with an unverified investment promoter.'),
        ('moderate', 'Can you send me the name of the company so I can research it?', 'Research is useful, but the sender has not identified a verifiable firm. The recipient should not join the group or provide information while investigating.'),
        ('bad', 'I''m interested. Where can I deposit the $500 to get started?', 'Depositing money into an unverified platform risks losing the funds and may expose additional financial information.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 23;

-- text-messages scenario source id 24
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Fake Bank Fraud Department', 'A caller follows up with a text claiming to be from the bank''s fraud department and asks the recipient to move money into a supposedly protected account.', 'Text Messages', 'Hard', false, true, 'This is an impersonation scam in which criminals pretend to be bank fraud investigators. They may use caller ID spoofing, convincing language, and references to real account information to appear legitimate. A bank will not ask customers to move money into a temporary security account to protect it. End the interaction and contact the bank through a trusted number or its official app. If money has already been transferred, contact the bank immediately.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 24, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Maple Bank Fraud Team', '1-705-555-0182', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 24;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '2:30 PM'),
        ('m2', 'outgoing', '2:34 PM'),
        ('m3', 'incoming', '2:35 PM'),
        ('m4', 'outgoing', '2:38 PM'),
        ('m5', 'incoming', '2:39 PM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 24
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 24, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Following our phone conversation, we have identified suspicious activity on your account.'),
        ('m1', 1, 'Your funds may be at risk unless immediate action is taken.'),
        ('m2', 0, 'I spoke with someone claiming to be from the bank, but I am not sure this is legitimate.'),
        ('m3', 0, 'Your account has been targeted by an internal fraud investigation.'),
        ('m3', 1, 'Transfer your balance to the temporary security account our specialist provided.'),
        ('m4', 0, 'I will not move any money until I speak with the bank directly.'),
        ('m5', 0, 'Please do not contact your branch because it may interfere with the investigation.'),
        ('m5', 1, 'Our specialist is waiting for your transfer confirmation.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 24;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('m1-s1', 'The sender relies on a previous phone conversation that has not been independently verified.'),
        ('m1-s2', 'The threat of losing funds creates pressure to follow the sender''s instructions.'),
        ('m3-s1', 'The claim of an internal investigation is used to make the unusual request appear authoritative.'),
        ('m3-s2', 'Banks do not require customers to transfer their money into a personal or temporary account to protect it from fraud.'),
        ('m5-s1', 'The sender actively discourages independent contact with the bank, preventing verification.'),
        ('m5-s2', 'The sender is pressuring the recipient to confirm a potentially fraudulent transfer.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 24;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'What should you do after receiving these instructions?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 24
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 24, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I''m not transferring anything. I''ll contact my bank directly using the number on my card.', 'This prevents the transfer and allows the real bank to investigate the possible impersonation attempt.'),
        ('moderate', 'I''m not moving my money until I receive further confirmation.', 'Refusing the transfer is essential, but waiting for another contact from the same unverified source is not a reliable way to investigate.'),
        ('bad', 'Okay, I''ll transfer the balance to the temporary security account.', 'The temporary account is controlled by the scammer, and the transfer may be difficult or impossible to reverse.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 24;

-- text-messages scenario source id 25
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Familiar Delivery Driver', 'A message appears to come from a known delivery service and references a real shipment, but requests an unexpected identity document through a link.', 'Text Messages', 'Hard', false, true, 'This is a sophisticated delivery-related identity phishing attempt. The message references a shipment the recipient is genuinely expecting, which makes the request more convincing. However, a real tracking reference does not prove that the sender or link is legitimate. A photo of government-issued identification can be used for identity fraud. Verify any unusual delivery requirement through the carrier''s official website or customer service before providing documents.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 25, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'NorthStar Delivery', '28473', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 25;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '10:20 AM'),
        ('m2', 'outgoing', '10:24 AM'),
        ('m3', 'incoming', '10:25 AM'),
        ('m4', 'outgoing', '10:29 AM'),
        ('m5', 'incoming', '10:30 AM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 25
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 25, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Your NorthStar Delivery shipment ending in 7314 is awaiting final verification.'),
        ('m1', 1, 'Upload a photo of your government-issued ID to complete delivery: northstar-verify.example'),
        ('m2', 0, 'I am expecting a package with that tracking number.'),
        ('m3', 0, 'This is a standard identity check for your shipment.'),
        ('m3', 1, 'Your package cannot be released until the upload is complete.'),
        ('m4', 0, 'I will verify this requirement with the carrier before uploading anything.'),
        ('m5', 0, 'The verification page is the only way to complete this process.'),
        ('m5', 1, 'Please submit your ID before the shipment is returned.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 25;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('m1-s2', 'The sender requests a highly sensitive identity document through an unfamiliar website.'),
        ('m3-s1', 'The sender describes the identity request as standard without providing a verifiable policy or reason.'),
        ('m3-s2', 'The threat of withholding the package pressures the recipient to disclose identity information.'),
        ('m5-s1', 'The sender insists on using the supplied page and does not offer an independent verification method.'),
        ('m5-s2', 'The threat of returning the shipment adds urgency to the request for sensitive information.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 25;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'How should you handle the identity verification request?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 25
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 25, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I''m not uploading my ID through this link. I''ll contact the carrier directly to verify the request.', 'This recognizes that the shipment may be real while independently verifying the unusual request for sensitive information.'),
        ('moderate', 'I''ll look online to see if other customers have received this message.', 'Looking for reports can provide context, but it cannot confirm whether this particular request is genuine. Direct carrier verification is safer.'),
        ('bad', 'The tracking number matches my package. I''ll upload my ID now.', 'Scammers can obtain or exploit real shipment information. A matching tracking reference does not make the link trustworthy.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 25;

-- text-messages scenario source id 26
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Payroll Direct Deposit Change', 'A text that appears to come from a workplace manager asks the recipient to update payroll banking information through an unfamiliar link.', 'Text Messages', 'Hard', false, true, 'This is a payroll phishing attempt. Scammers impersonate managers or human resources staff to collect employee login credentials and banking information. The request may appear credible because payroll updates are a normal workplace process. However, a change to the usual system should be verified through established internal channels before any information is entered. Never use an unexpected link to update direct deposit details.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 26, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Chris - HR', '1-705-555-0139', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 26;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '8:12 AM'),
        ('m2', 'outgoing', '8:16 AM'),
        ('m3', 'incoming', '8:17 AM'),
        ('m4', 'outgoing', '8:20 AM'),
        ('m5', 'incoming', '8:21 AM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 26
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 26, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Hi, payroll is being updated ahead of the next pay period.'),
        ('m1', 1, 'All employees need to reconfirm their direct deposit details today.'),
        ('m2', 0, 'Is this being handled through the usual employee portal?'),
        ('m3', 0, 'We are using a temporary payroll portal this time.'),
        ('m3', 1, 'Please sign in here and enter your banking information: employee-payroll.example'),
        ('m4', 0, 'I will confirm this with HR through our normal workplace contact.'),
        ('m5', 0, 'That is fine, but the update must be completed before noon to avoid a payroll delay.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 26;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('m1-s1', 'The message announces an unexpected payroll process change through an informal channel.'),
        ('m1-s2', 'The deadline creates pressure to update sensitive financial information quickly.'),
        ('m3-s1', 'The sender claims that a temporary portal is being used instead of the established employee system.'),
        ('m3-s2', 'The unfamiliar website requests banking information and may be designed to steal employee credentials or direct deposit details.'),
        ('m5-s1', 'The sender uses the threat of a payroll delay to discourage the recipient from taking time to verify the request.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 26;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'What should you do about the payroll update?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 26
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 26, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I''ll contact HR through our usual workplace channel before entering any banking information.', 'This confirms whether the change is legitimate and protects the recipient''s banking and employee account information.'),
        ('moderate', 'I''ll wait until I receive an official email about this update.', 'Waiting for an official communication is cautious, but the recipient should also verify the request directly with HR.'),
        ('bad', 'I''ll use the link now so my next paycheque isn''t delayed.', 'The link may collect sensitive banking information and redirect the recipient''s wages.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 26;

-- text-messages scenario source id 27
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Real Bank Alert with a Suspicious Follow-Up', 'A legitimate transaction alert is followed by a suspicious message from someone claiming to be a bank employee.', 'Text Messages', 'Hard', false, true, 'This scenario combines a legitimate-looking security notification with a fraudulent follow-up. The original transaction alert directs the recipient to contact the bank using the number on their card. A scammer then attempts to exploit the recipient''s concern by impersonating a fraud specialist and requesting a one-time code. This demonstrates why a genuine first message does not make every later message in a conversation trustworthy. Never share one-time codes, even with someone claiming to work for your bank.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 27, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Maple Bank Alerts', '1-705-555-0182', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 27;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '11:05 AM'),
        ('m2', 'outgoing', '11:08 AM'),
        ('m3', 'incoming', '11:10 AM'),
        ('m4', 'outgoing', '11:12 AM'),
        ('m5', 'incoming', '11:13 AM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 27
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 27, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Maple Bank alert: A $642.18 online purchase was declined on your account.'),
        ('m1', 1, 'If you do not recognize this attempt, contact the bank using the number on your card.'),
        ('m2', 0, 'I did not attempt that purchase.'),
        ('m3', 0, 'Hello, this is the bank''s fraud specialist following up on your alert.'),
        ('m3', 1, 'We need to verify your identity before blocking the transaction.'),
        ('m4', 0, 'I will contact the bank directly using the number on my card.'),
        ('m5', 0, 'For security reasons, please provide the one-time code sent to your phone so we can confirm your identity.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 27;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('m3-s1', 'The sender claims to be a bank employee but has not been independently verified.'),
        ('m3-s2', 'The sender introduces an identity-verification process through an unsolicited text conversation.'),
        ('m5-s1', 'The sender requests a one-time security code, which could authorize access to the recipient''s account.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 27;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'How should you handle the follow-up request for a one-time code?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 27
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 27, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I''m not sharing any verification codes. I''ll call my bank directly using the number on my card.', 'This preserves account security and allows the real bank to investigate the declined transaction.'),
        ('moderate', 'I won''t share the code. I''ll check my banking app first.', 'This avoids sharing the code and provides some independent verification, but contacting the bank directly is the stronger response.'),
        ('bad', 'The code is 638204. Can you confirm the transaction now?', 'A legitimate alert does not authenticate a later sender, and sharing the code could allow unauthorized account access.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 27;

-- text-messages scenario source id 28
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The E-Transfer Deposit Confirmation', 'A recipient receives a plausible payment notification from a familiar contact, but the sender asks them to follow a link to release the funds.', 'Text Messages', 'Hard', false, true, 'This is an e-transfer phishing attempt. The message is particularly convincing because the recipient is expecting a payment from someone they know. However, scammers can exploit that expectation by sending fake payment notifications with fraudulent deposit links. Check the bank account directly or confirm the transfer with the sender through a separate channel. Do not enter banking credentials through a link in an unexpected text.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 28, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Interac Payment', '1-647-555-0141', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 28;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '1:04 PM'),
        ('m2', 'outgoing', '1:07 PM'),
        ('m3', 'incoming', '1:08 PM'),
        ('m4', 'outgoing', '1:11 PM'),
        ('m5', 'incoming', '1:12 PM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 28
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 28, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'You have received an e-transfer of $275.00 from Sam.'),
        ('m1', 1, 'Accept your transfer here: interac-deposit.example'),
        ('m2', 0, 'I was expecting a payment from Sam.'),
        ('m3', 0, 'The transfer is ready for deposit.'),
        ('m3', 1, 'Your bank account must be reverified before the funds can be released.'),
        ('m4', 0, 'I will check my bank account directly before doing anything.'),
        ('m5', 0, 'The deposit link will remain active for only 30 minutes.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 28;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderName', 'The sender name imitates a payment service but does not establish that the message came from an official payment notification system.'),
        ('m1-s2', 'The unfamiliar domain may imitate a legitimate payment acceptance page.'),
        ('m3-s2', 'The recipient is asked to reverify banking information to receive an expected payment.'),
        ('m5-s1', 'The short expiry window creates urgency and discourages independent verification.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 28;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'What should you do when the payment notification arrives?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 28
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 28, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I''ll check my bank account directly. I''ll also confirm with Sam that the transfer was actually sent.', 'This verifies both the payment and its source without using the suspicious deposit link.'),
        ('moderate', 'Hey Sam, did you just send me the $275 transfer?', 'Confirming with Sam is useful, but the recipient should also verify the funds through their own bank.'),
        ('bad', 'I''ll open the link and enter my banking details to accept the payment.', 'An expected payment does not make an unsolicited link legitimate. The page could steal banking credentials.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 28;

-- text-messages scenario source id 29
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Fake Police Fine', 'A text claims that a court or police fine is overdue and threatens legal consequences unless payment is made through a link.', 'Text Messages', 'Hard', false, true, 'This is a government or law-enforcement impersonation scam. Scammers use official-sounding language and threats of legal action to frighten recipients into paying fraudulent fines. The recipient should not use the supplied payment link. If a fine may exist, verify it directly through the relevant court or government authority using independently obtained contact information.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 29, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Provincial Court Notice', '1-438-555-0186', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 29;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '7:55 AM'),
        ('m2', 'outgoing', '7:59 AM'),
        ('m3', 'incoming', '8:00 AM'),
        ('m4', 'outgoing', '8:04 AM'),
        ('m5', 'incoming', '8:05 AM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 29
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 29, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'An outstanding traffic fine of $195.00 has been registered under your name.'),
        ('m1', 1, 'Failure to pay may result in additional legal action.'),
        ('m2', 0, 'I have not received any notice about a traffic fine.'),
        ('m3', 0, 'The notice was issued electronically.'),
        ('m3', 1, 'You can review the fine and submit payment here: provincial-court-pay.example'),
        ('m4', 0, 'I will contact the court through its official website to verify this.'),
        ('m5', 0, 'Immediate payment is recommended to prevent further penalties.'),
        ('m5', 1, 'The online payment option may be removed after today.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 29;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('senderName', 'The sender uses an official-sounding title without identifying a specific court or jurisdiction.'),
        ('m1-s1', 'The alleged fine is not accompanied by identifiable case, ticket, or issuing-authority information.'),
        ('m1-s2', 'The threat of legal consequences is used to pressure the recipient into paying.'),
        ('m3-s1', 'The claim that the notice was issued electronically is vague and does not establish that the fine is genuine.'),
        ('m3-s2', 'The unfamiliar payment website may be designed to collect money and personal information.'),
        ('m5-s1', 'The sender creates an urgent payment deadline rather than encouraging independent verification.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 29;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'How should you respond to the alleged traffic fine?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 29
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 29, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I''ll verify this directly with the relevant court before making any payment.', 'This protects the recipient from the fraudulent payment page while ensuring that any genuine legal notice is checked.'),
        ('moderate', 'I haven''t received any official notice. I''ll wait for one before taking action.', 'Ignoring the suspicious link is sensible, but independently checking with the relevant authority provides greater certainty.'),
        ('bad', 'I don''t want any legal trouble. I''ll pay the fine through the link now.', 'The threat is designed to pressure the recipient into sending money to a fraudulent payment page.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 29;

-- text-messages scenario source id 30
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Compromised Social Media Contact', 'A familiar contact sends a believable request to vote in an online competition, but the link leads to a fake login page.', 'Text Messages', 'Hard', false, true, 'This is a social media credential phishing attempt. The message appears to come from someone the recipient knows, which makes the request more convincing. However, the friend''s account may have been compromised. The fake voting page is designed to collect social media login details, which could then be used to take over the recipient''s account and send similar messages to their contacts. Contact the friend through another channel and report the suspicious link. If credentials have already been entered, change the password through the official platform and review account security.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'text-messages', 30, id FROM inserted;

INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label)
SELECT m.generated_id, 'Jamie', '1-705-555-0157', 'Today'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'text-messages' AND m.source_id = 30;

WITH inserted AS (
    INSERT INTO text_messages (scenario_id, message_key, direction, timestamp)
    SELECT m.generated_id, v.message_key, v.direction, v.timestamp
    FROM seed_scenario_id_map AS m
    JOIN (VALUES
        ('m1', 'incoming', '6:18 PM'),
        ('m2', 'outgoing', '6:21 PM'),
        ('m3', 'incoming', '6:22 PM'),
        ('m4', 'outgoing', '6:25 PM'),
        ('m5', 'incoming', '6:26 PM')
    ) AS v(message_key, direction, timestamp) ON TRUE
    WHERE m.source_category = 'text-messages' AND m.source_id = 30
    RETURNING scenario_id, message_key, id
)
INSERT INTO seed_message_id_map (source_category, source_scenario_id, message_key, generated_id)
SELECT 'text-messages', 30, message_key, id FROM inserted;

INSERT INTO text_message_sentences (message_id, sentence_order, sentence)
SELECT mm.generated_id, v.sentence_order, v.sentence
FROM seed_message_id_map AS mm
JOIN (VALUES
        ('m1', 0, 'Hey, could you do me a favour?'),
        ('m1', 1, 'I am in an online photography competition and could use your vote.'),
        ('m2', 0, 'Sure, what do I need to do?'),
        ('m3', 0, 'Just open this page and sign in to vote: photo-vote.example'),
        ('m3', 1, 'It only takes a minute.'),
        ('m4', 0, 'Why does the voting page need me to sign in with my social media account?'),
        ('m5', 0, 'That is how the competition verifies votes.'),
        ('m5', 1, 'Please vote soon because the competition closes tonight.')
    ) AS v(message_key, sentence_order, sentence) ON v.message_key = mm.message_key
WHERE mm.source_category = 'text-messages' AND mm.source_scenario_id = 30;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('m3-s1', 'The unfamiliar website requests social media login credentials to participate in an unrelated competition.'),
        ('m3-s2', 'The sender minimizes the request by describing it as quick and easy, discouraging scrutiny.'),
        ('m5-s1', 'The explanation for requiring social media credentials is vague and does not establish that the website is legitimate.'),
        ('m5-s2', 'The competition deadline creates urgency and encourages the recipient to overlook the suspicious login request.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'text-messages' AND m.source_id = 30;

WITH inserted AS (
    INSERT INTO bonus_responses (scenario_id, prompt)
    SELECT m.generated_id, 'What should you do before voting in the competition?'
    FROM seed_scenario_id_map AS m
    WHERE m.source_category = 'text-messages' AND m.source_id = 30
    RETURNING id
)
INSERT INTO seed_bonus_response_id_map (source_category, source_scenario_id, generated_id)
SELECT 'text-messages', 30, id FROM inserted;

INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation)
SELECT b.generated_id, v.tier, v.response_text, v.explanation
FROM seed_bonus_response_id_map AS b
JOIN (VALUES
        ('perfect', 'I''ll check with you another way first. I''m not signing into my account through that link.', 'This recognizes the possibility of a compromised contact and avoids entering credentials into an unverified website.'),
        ('moderate', 'I''ll open the page, but I won''t enter my password.', 'Avoiding password entry is good, but opening an unfamiliar link still carries risk, and a convincing page can be fraudulent.'),
        ('bad', 'Of course! I''ll sign in and vote for you now.', 'A familiar contact''s account may be compromised, and the page may steal the recipient''s login credentials.')
    ) AS v(tier, response_text, explanation) ON TRUE
WHERE b.source_category = 'text-messages' AND b.source_scenario_id = 30;

-- websites scenario source id 1
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Million-th Visitor', 'A flashy page claims you are the one millionth visitor and must pay a small shipping fee to claim a gift card.', 'Websites', 'Easy', false, true, 'This is a prize scam. The page promises a valuable reward, adds a countdown to rush you, and then asks for a small payment so it can capture your credit card details and personal information. Real giveaways have named organizers, published rules, and never charge you to receive a prize. Close the page without entering anything.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'websites', 1, id FROM inserted;

INSERT INTO website_scenarios (scenario_id, url, page_title)
SELECT m.generated_id, 'https://giftcard-winner-prize.example/claim', 'Prize Claim Center'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'websites' AND m.source_id = 1;

INSERT INTO website_blocks (scenario_id, block_order, block_type, content)
SELECT m.generated_id, v.block_order, v.block_type, v.content
FROM seed_scenario_id_map AS m
JOIN (VALUES
        (0, 'heading', '{"level": 2, "text": "Congratulations! You''ve Been Selected"}'::jsonb),
        (1, 'alert', '{"sentences": ["You are today''s 1,000,000th visitor!", "Claim your $500 gift card in the next 4 minutes or it will expire."]}'::jsonb),
        (2, 'image', '{"src": "", "alt": "Gift card prize illustration", "caption": "Limited-time prize"}'::jsonb),
        (3, 'form', '{"title": "Where should we send your prize?", "fields": [{"label": "Full name", "placeholder": "Jane Smith", "inputType": "text"}, {"label": "Email address", "placeholder": "jane@example.com", "inputType": "email"}, {"label": "Mobile number", "placeholder": "705-555-0100", "inputType": "tel"}, {"label": "Credit card number", "placeholder": "0000 0000 0000 0000", "inputType": "text"}], "submitLabel": "Pay $1.99 Shipping & Claim"}'::jsonb)
    ) AS v(block_order, block_type, content) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 1;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('url', 'The domain is a generic prize site and does not belong to any known retailer that would be giving away a gift card.'),
        ('block-2-s1', 'Random ''visitor number'' prizes are a classic bait tactic. Nobody is tracking visitors to give away money.'),
        ('block-2-s2', 'The countdown creates artificial pressure so you act before thinking.'),
        ('block-4', 'A free prize should never require a credit card number, even for ''shipping'' on what is supposedly a digital gift card.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 1;

-- websites scenario source id 2
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Streaming Account Locked', 'A page claims a streaming account is locked and asks for a password and full card details to restore it.', 'Websites', 'Easy', false, true, 'This is a credential and card phishing page. It copies the look of a streaming service, claims there is a billing problem, and collects your password and payment details at once. If you are worried about your account, open the official app or type the service''s real address yourself rather than using a link you were sent.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'websites', 2, id FROM inserted;

INSERT INTO website_scenarios (scenario_id, url, page_title)
SELECT m.generated_id, 'https://streamflix-billing-update.example/login', 'Streamflix Billing Update'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'websites' AND m.source_id = 2;

INSERT INTO website_blocks (scenario_id, block_order, block_type, content)
SELECT m.generated_id, v.block_order, v.block_type, v.content
FROM seed_scenario_id_map AS m
JOIN (VALUES
        (0, 'alert', '{"sentences": ["Your account has been locked due to a payment failure.", "Update your billing details within 24 hours to avoid permanent cancellation."]}'::jsonb),
        (1, 'form', '{"title": "Update payment information", "fields": [{"label": "Email", "placeholder": "you@example.com", "inputType": "email"}, {"label": "Password", "placeholder": "Your password", "inputType": "password"}, {"label": "Card number", "placeholder": "0000 0000 0000 0000", "inputType": "text"}, {"label": "Expiry date", "placeholder": "MM/YY", "inputType": "text"}, {"label": "Security code (CVV)", "placeholder": "123", "inputType": "text"}], "submitLabel": "Restore Account"}'::jsonb),
        (2, 'text', '{"sentences": ["We''re sorry for the inconvenience.", "Thank you for being a valued member."]}'::jsonb)
    ) AS v(block_order, block_type, content) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 2;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('url', 'The address is a hyphenated look-alike that adds extra words to the brand name instead of using the service''s real domain.'),
        ('block-1-s2', 'The 24-hour deadline and threat of permanent cancellation push you to act without checking your real account.'),
        ('block-2', 'The form collects your password together with full card details, which a real billing page would never ask for in one step.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 2;

-- websites scenario source id 3
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Library Hours Page', 'A public library website lists branch hours, holiday closures, and a link to the online catalog.', 'Websites', 'Easy', false, false, 'This is a normal informational page. The address is a clean, consistent domain, the content is specific and easy to check, and nothing asks for money, passwords, or personal details. Not every website is a trap, and being able to recognize a safe page is just as important as spotting a scam.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'websites', 3, id FROM inserted;

INSERT INTO website_scenarios (scenario_id, url, page_title)
SELECT m.generated_id, 'https://www.citylibrary.example/hours', 'Hours and Locations'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'websites' AND m.source_id = 3;

INSERT INTO website_blocks (scenario_id, block_order, block_type, content)
SELECT m.generated_id, v.block_order, v.block_type, v.content
FROM seed_scenario_id_map AS m
JOIN (VALUES
        (0, 'heading', '{"level": 3, "text": "Main Branch"}'::jsonb),
        (1, 'text', '{"sentences": ["The Main Branch is open Monday to Friday from 9 AM to 8 PM.", "Saturday hours are 10 AM to 5 PM, and we are closed on Sundays."]}'::jsonb),
        (2, 'text', '{"sentences": ["The library will be closed on December 25 and 26.", "Reduced hours apply on December 24 and December 31."]}'::jsonb),
        (3, 'link', '{"label": "Browse the online catalog", "url": "https://www.citylibrary.example/catalog"}'::jsonb)
    ) AS v(block_order, block_type, content) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 3;

-- websites scenario source id 4
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Virus Warning Pop-Up', 'A page shows a loud alert claiming your device is infected and tells you to call a support number.', 'Websites', 'Easy', false, true, 'This is a tech support scam. Fake virus alerts use scary language and a phone number to reach victims, who are then charged for useless services or tricked into installing remote access software. Close the tab or the browser. If it will not close, restart your device and do not call the number.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'websites', 4, id FROM inserted;

INSERT INTO website_scenarios (scenario_id, url, page_title)
SELECT m.generated_id, 'https://pc-security-alert.example/scan', 'WARNING: Your Computer Is Infected'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'websites' AND m.source_id = 4;

INSERT INTO website_blocks (scenario_id, block_order, block_type, content)
SELECT m.generated_id, v.block_order, v.block_type, v.content
FROM seed_scenario_id_map AS m
JOIN (VALUES
        (0, 'modal', '{"title": "Critical Security Alert", "sentences": ["3 viruses were found on your device.", "Call Technical Support now at 1-800-555-0166 to avoid data loss."], "buttonLabel": "Call Now"}'::jsonb),
        (1, 'text', '{"sentences": ["Do not close this window or restart your computer."]}'::jsonb)
    ) AS v(block_order, block_type, content) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 4;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('url', 'The address is an unfamiliar security-sounding domain, not your operating system, browser, or antivirus provider.'),
        ('title', 'The all-caps warning is designed to frighten you. Websites cannot actually scan your device for viruses.'),
        ('block-1', 'Official security tools do not announce themselves with a generic ''Critical Security Alert'' inside a web page.'),
        ('block-1-s1', 'A website has no ability to detect viruses on your device, so this claim is invented.'),
        ('block-1-s2', 'Calling the number connects you with a scammer who will try to get payment or remote access to your computer.'),
        ('block-1-button', 'The button pushes you toward the phone number the scammers want you to call.'),
        ('block-2-s1', 'Telling you not to close the window or restart is meant to trap you into following the instructions.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 4;

-- websites scenario source id 5
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Pizza Shop Online Ordering', 'A local pizzeria''s ordering page asks for a name, phone number, and delivery address.', 'Websites', 'Easy', false, false, 'This is a legitimate ordering page. The information requested, a name, phone number, and delivery address, is exactly what a restaurant needs to deliver food. Nothing asks for a password or a card number up front, there is no countdown or threat, and the business explains how payment works. Asking for personal details is not automatically a red flag. What matters is whether the request makes sense for the task.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'websites', 5, id FROM inserted;

INSERT INTO website_scenarios (scenario_id, url, page_title)
SELECT m.generated_id, 'https://www.cornerslicepizza.example/order', 'Order Online'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'websites' AND m.source_id = 5;

INSERT INTO website_blocks (scenario_id, block_order, block_type, content)
SELECT m.generated_id, v.block_order, v.block_type, v.content
FROM seed_scenario_id_map AS m
JOIN (VALUES
        (0, 'text', '{"sentences": ["Choose pickup or delivery at checkout.", "Payment is accepted by card or cash on pickup."]}'::jsonb),
        (1, 'form', '{"title": "Your order details", "fields": [{"label": "Name", "placeholder": "Your name", "inputType": "text"}, {"label": "Phone number", "placeholder": "705-555-0100", "inputType": "tel"}, {"label": "Delivery address", "placeholder": "Street address", "inputType": "text"}], "submitLabel": "Review Order"}'::jsonb),
        (2, 'text', '{"sentences": ["You will review your order before paying.", "Card details are entered on our payment provider''s secure page."]}'::jsonb)
    ) AS v(block_order, block_type, content) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 5;

-- websites scenario source id 6
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('90% Off Designer Shoes', 'An online store sells luxury shoes at an impossible price and only accepts unusual payment methods.', 'Websites', 'Easy', false, true, 'This is a fake online store. These sites advertise famous products at unrealistic prices, push urgency, and insist on payment methods that cannot be refunded. Victims either receive nothing or a cheap knock-off. Before buying from an unfamiliar store, check the address, look for independent reviews, and be suspicious of prices that seem impossible.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'websites', 6, id FROM inserted;

INSERT INTO website_scenarios (scenario_id, url, page_title)
SELECT m.generated_id, 'https://designer-outlet-clearance.example/shop', 'Huge Clearance: 90% Off Designer Shoes'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'websites' AND m.source_id = 6;

INSERT INTO website_blocks (scenario_id, block_order, block_type, content)
SELECT m.generated_id, v.block_order, v.block_type, v.content
FROM seed_scenario_id_map AS m
JOIN (VALUES
        (0, 'alert', '{"sentences": ["Only 3 pairs left at this price!", "Sale ends in 10 minutes."]}'::jsonb),
        (1, 'image', '{"src": "", "alt": "Designer sneakers product photo", "caption": "Limited edition sneakers"}'::jsonb),
        (2, 'text', '{"sentences": ["Original price $350. Now only $29.", "We only accept payment by gift card or wire transfer."]}'::jsonb),
        (3, 'button', '{"label": "Buy Now", "tone": "danger"}'::jsonb)
    ) AS v(block_order, block_type, content) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 6;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('url', 'A generic ''outlet clearance'' domain does not identify the brand or an authorized retailer.'),
        ('title', 'A 90% discount on a designer product is far too good to be true.'),
        ('block-1-s1', 'Fake scarcity is used to make you buy before you can think.'),
        ('block-1-s2', 'The short deadline is another pressure tactic.'),
        ('block-3-s1', 'A $29 price on a $350 item suggests the product is counterfeit or does not exist.'),
        ('block-3-s2', 'Gift cards and wire transfers cannot be reversed. Legitimate stores accept credit cards or trusted payment services that offer buyer protection.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 6;

-- websites scenario source id 7
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Updated Bank Sign-In', 'A bank-looking sign-in page announces a new security process and asks for extra credentials.', 'Websites', 'Medium', false, true, 'This is a bank phishing page. It looks like a normal sign-in, but the domain is not the bank''s and the form asks for a PIN, which a real online banking sign-in never requires. Always go to your bank by typing its address yourself or using its official app, and treat any change to the sign-in process as suspicious until you confirm it with the bank.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'websites', 7, id FROM inserted;

INSERT INTO website_scenarios (scenario_id, url, page_title)
SELECT m.generated_id, 'https://maplebank-secure-login.example/signin', 'Maple Bank Online Banking'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'websites' AND m.source_id = 7;

INSERT INTO website_blocks (scenario_id, block_order, block_type, content)
SELECT m.generated_id, v.block_order, v.block_type, v.content
FROM seed_scenario_id_map AS m
JOIN (VALUES
        (0, 'heading', '{"level": 2, "text": "Sign in to your account"}'::jsonb),
        (1, 'text', '{"sentences": ["For your security, we have updated our sign-in process.", "Please enter your card number, PIN, and password to continue."]}'::jsonb),
        (2, 'form', '{"title": "Secure sign-in", "fields": [{"label": "Card number", "placeholder": "0000 0000 0000 0000", "inputType": "text"}, {"label": "PIN", "placeholder": "4-digit PIN", "inputType": "password"}, {"label": "Password", "placeholder": "Online banking password", "inputType": "password"}], "submitLabel": "Sign In"}'::jsonb)
    ) AS v(block_order, block_type, content) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 7;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('url', 'The domain adds ''secure-login'' to the bank''s name rather than using the bank''s official address.'),
        ('block-2-s1', 'A sudden ''updated process'' is a common excuse to justify collecting more information than usual.'),
        ('block-2-s2', 'Banks do not ask for your card PIN together with your online banking password.'),
        ('block-3', 'The form is designed to collect your card number, PIN, and password so criminals can access your account and your money.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 7;

-- websites scenario source id 8
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Real Bank Sign-In Page', 'A bank sign-in page asks only for a username and password and warns customers about common scams.', 'Websites', 'Medium', false, false, 'This is the real sign-in page. The domain is the bank''s own address, the form asks only for a username and password, and the page reminds customers never to share a PIN or one-time code. Compare it with the fake version: the two pages look similar, but the address and the information requested are what give the fake away. Always check both.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'websites', 8, id FROM inserted;

INSERT INTO website_scenarios (scenario_id, url, page_title)
SELECT m.generated_id, 'https://www.maplebank.example/signin', 'Maple Bank Online Banking'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'websites' AND m.source_id = 8;

INSERT INTO website_blocks (scenario_id, block_order, block_type, content)
SELECT m.generated_id, v.block_order, v.block_type, v.content
FROM seed_scenario_id_map AS m
JOIN (VALUES
        (0, 'heading', '{"level": 2, "text": "Sign in to your account"}'::jsonb),
        (1, 'text', '{"sentences": ["Sign in with your username and password.", "Maple Bank will never ask for your PIN or a one-time code by phone, text, or email."]}'::jsonb),
        (2, 'form', '{"title": "Sign in", "fields": [{"label": "Username", "placeholder": "Username", "inputType": "text"}, {"label": "Password", "placeholder": "Password", "inputType": "password"}], "submitLabel": "Sign In"}'::jsonb),
        (3, 'link', '{"label": "Forgot your password?", "url": "https://www.maplebank.example/reset"}'::jsonb)
    ) AS v(block_order, block_type, content) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 8;

-- websites scenario source id 9
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Redelivery Fee', 'A tracking page says a delivery failed and asks for card details to pay a redelivery fee.', 'Websites', 'Medium', false, true, 'This is a fake delivery fee page. Scammers use small amounts so victims do not hesitate, then use the stolen card details for larger charges. If you are expecting a package, check its status on the carrier''s official website or app by typing the address yourself.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'websites', 9, id FROM inserted;

INSERT INTO website_scenarios (scenario_id, url, page_title)
SELECT m.generated_id, 'https://northstar-redelivery.example/track/7314', 'Reschedule Your Delivery'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'websites' AND m.source_id = 9;

INSERT INTO website_blocks (scenario_id, block_order, block_type, content)
SELECT m.generated_id, v.block_order, v.block_type, v.content
FROM seed_scenario_id_map AS m
JOIN (VALUES
        (0, 'text', '{"sentences": ["We were unable to deliver your package today.", "A redelivery fee of $1.95 is required to schedule a new attempt."]}'::jsonb),
        (1, 'form', '{"title": "Redelivery payment", "fields": [{"label": "Name on card", "placeholder": "Full name", "inputType": "text"}, {"label": "Card number", "placeholder": "0000 0000 0000 0000", "inputType": "text"}, {"label": "Expiry date", "placeholder": "MM/YY", "inputType": "text"}, {"label": "Security code (CVV)", "placeholder": "123", "inputType": "text"}], "submitLabel": "Pay $1.95"}'::jsonb),
        (2, 'alert', '{"sentences": ["Your package will be returned to the sender within 12 hours."]}'::jsonb)
    ) AS v(block_order, block_type, content) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 9;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('url', 'The page uses a separate ''redelivery'' domain instead of the carrier''s official website.'),
        ('block-1-s2', 'A tiny fee for redelivery is a common way to get card details without raising alarms.'),
        ('block-2', 'The page collects full card details for a trivial amount, which is what the scammers actually want.'),
        ('block-3-s1', 'The 12-hour return threat is meant to rush you into paying.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 9;

-- websites scenario source id 10
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('College Course Registration', 'A college registration page asks students to sign in with a student number to view available course sections.', 'Websites', 'Medium', false, false, 'This is a legitimate registration page. It asks for a student number and password, which is normal for a student portal on the college''s own domain. The deadline is a real calendar date rather than a countdown, and the page points you to an official contact page for help. A deadline on its own is not suspicious. The tactic is a problem when it is used to rush you into giving up information.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'websites', 10, id FROM inserted;

INSERT INTO website_scenarios (scenario_id, url, page_title)
SELECT m.generated_id, 'https://www.northernlakescollege.example/register', 'Course Registration'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'websites' AND m.source_id = 10;

INSERT INTO website_blocks (scenario_id, block_order, block_type, content)
SELECT m.generated_id, v.block_order, v.block_type, v.content
FROM seed_scenario_id_map AS m
JOIN (VALUES
        (0, 'text', '{"sentences": ["Registration for the winter term closes on January 8.", "Sign in with your student account to view available sections."]}'::jsonb),
        (1, 'form', '{"title": "Student sign-in", "fields": [{"label": "Student number", "placeholder": "e.g. A00123456", "inputType": "text"}, {"label": "Password", "placeholder": "Password", "inputType": "password"}], "submitLabel": "Sign In"}'::jsonb),
        (2, 'text', '{"sentences": ["Need help? Contact the Registrar''s Office through the Contact page."]}'::jsonb),
        (3, 'link', '{"label": "Contact the Registrar", "url": "https://www.northernlakescollege.example/contact"}'::jsonb)
    ) AS v(block_order, block_type, content) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 10;

-- websites scenario source id 11
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Work-From-Home Application', 'A job posting promises high pay for no experience but asks for a fee and a Social Insurance Number up front.', 'Websites', 'Medium', false, true, 'This is a job scam. It lures people with high pay, then collects fees and sensitive identity information. Real employers never charge applicants, and they ask for a SIN only after hiring. Confirm any employer through its official website and be cautious when a posting is vague about the company itself.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'websites', 11, id FROM inserted;

INSERT INTO website_scenarios (scenario_id, url, page_title)
SELECT m.generated_id, 'https://careers-northbridge-hiring.example/apply', 'Remote Data Entry Specialist'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'websites' AND m.source_id = 11;

INSERT INTO website_blocks (scenario_id, block_order, block_type, content)
SELECT m.generated_id, v.block_order, v.block_type, v.content
FROM seed_scenario_id_map AS m
JOIN (VALUES
        (0, 'text', '{"sentences": ["Earn $45 per hour working from home with no experience required.", "Positions are limited and filling quickly."]}'::jsonb),
        (1, 'text', '{"sentences": ["Applicants must pay a $75 background check fee before an interview can be scheduled.", "Payment is accepted by gift card only."]}'::jsonb),
        (2, 'form', '{"title": "Application form", "fields": [{"label": "Full name", "placeholder": "Full name", "inputType": "text"}, {"label": "Email address", "placeholder": "you@example.com", "inputType": "email"}, {"label": "Social Insurance Number", "placeholder": "000 000 000", "inputType": "text"}], "submitLabel": "Submit Application"}'::jsonb)
    ) AS v(block_order, block_type, content) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 11;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('block-1-s1', 'High pay with no experience or qualifications is far above what a real data entry job would offer.'),
        ('block-1-s2', 'Pressure about limited positions pushes applicants to skip research.'),
        ('block-2-s1', 'Legitimate employers do not charge applicants a fee to be interviewed.'),
        ('block-2-s2', 'Gift cards are untraceable and are never a normal way to pay a hiring fee.'),
        ('block-3', 'Asking for a Social Insurance Number at the application stage is an identity theft risk. Real employers only need it after a job offer.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 11;

-- websites scenario source id 12
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Password Reset Page', 'A streaming service''s own page lets a user choose a new password after requesting a reset.', 'Websites', 'Medium', false, false, 'This is a genuine password reset page. It is on the service''s official domain, only asks for a new password, and does not request a card number, an old password, or any payment. It also makes clear you can ignore the page if you did not ask for the reset. If you reach a page like this because of an email you did not expect, go to the service by typing its address yourself and check your account instead.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'websites', 12, id FROM inserted;

INSERT INTO website_scenarios (scenario_id, url, page_title)
SELECT m.generated_id, 'https://www.streamflix.example/account/reset-password', 'Reset Your Password'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'websites' AND m.source_id = 12;

INSERT INTO website_blocks (scenario_id, block_order, block_type, content)
SELECT m.generated_id, v.block_order, v.block_type, v.content
FROM seed_scenario_id_map AS m
JOIN (VALUES
        (0, 'text', '{"sentences": ["We received a request to reset the password for your account.", "If you did not make this request, you can ignore this page and your password will stay the same."]}'::jsonb),
        (1, 'form', '{"title": "Choose a new password", "fields": [{"label": "New password", "placeholder": "At least 12 characters", "inputType": "password"}, {"label": "Confirm new password", "placeholder": "Repeat your password", "inputType": "password"}], "submitLabel": "Save Password"}'::jsonb),
        (2, 'link', '{"label": "Back to sign in", "url": "https://www.streamflix.example/login"}'::jsonb)
    ) AS v(block_order, block_type, content) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 12;

-- websites scenario source id 13
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Benefit Verification Portal', 'An official-looking portal says you qualify for a government credit and asks you to verify your identity and banking login.', 'Websites', 'Hard', false, true, 'This is a government impersonation phishing page. It combines a professional design, a small but believable payment, and security language to seem credible. The giveaway is what it asks for: your SIN, date of birth, and banking login all at once. Government agencies never ask for banking passwords. Check for real benefits by signing in to your official government account, reached by typing the address yourself.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'websites', 13, id FROM inserted;

INSERT INTO website_scenarios (scenario_id, url, page_title)
SELECT m.generated_id, 'https://www.canada-benefits-portal.example/verify', 'Benefit and Tax Credit Verification'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'websites' AND m.source_id = 13;

INSERT INTO website_blocks (scenario_id, block_order, block_type, content)
SELECT m.generated_id, v.block_order, v.block_type, v.content
FROM seed_scenario_id_map AS m
JOIN (VALUES
        (0, 'heading', '{"level": 2, "text": "Verify Your Eligibility"}'::jsonb),
        (1, 'text', '{"sentences": ["Our records show you may be eligible for a one-time credit of $412.00.", "Verify your identity to have the payment deposited within 2 business days."]}'::jsonb),
        (2, 'form', '{"title": "Identity and deposit verification", "fields": [{"label": "Social Insurance Number", "placeholder": "000 000 000", "inputType": "text"}, {"label": "Date of birth", "placeholder": "", "inputType": "date"}, {"label": "Online banking user ID", "placeholder": "User ID", "inputType": "text"}, {"label": "Online banking password", "placeholder": "Password", "inputType": "password"}], "submitLabel": "Verify and Receive Payment"}'::jsonb),
        (3, 'text', '{"sentences": ["This secure portal is protected with 256-bit encryption."]}'::jsonb)
    ) AS v(block_order, block_type, content) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 13;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('url', 'The address is a third-party domain styled to look official. Government services use their own official domains, not a generic ''benefits portal'' address.'),
        ('block-2-s1', 'An unexpected credit with no identified program, tax year, or notice is a lure.'),
        ('block-2-s2', 'The promise of a quick deposit encourages you to hand over sensitive information.'),
        ('block-3', 'No government payment process needs your online banking user ID and password. This would let criminals log in to your bank.'),
        ('block-4-s1', 'Mentioning encryption is meant to create a false sense of safety. Any fake site can claim this, and it says nothing about who runs the page.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 13;

-- websites scenario source id 14
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Winter Food Drive Donation Page', 'A food bank''s donation page shares a campaign deadline and sends donors to a payment processor to pay.', 'Websites', 'Hard', false, false, 'This is a legitimate charity page. It could look suspicious because it asks for money, mentions a deadline, and uses an emotional appeal. However, the domain is the organization''s own, the form asks only for a name, email, and amount, card details are handled on a separate payment processor, and the page lists a charity registration number you can look up with the national charity registry. Giving to a charity is safest when you go to the organization''s website yourself rather than responding to an unexpected message.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'websites', 14, id FROM inserted;

INSERT INTO website_scenarios (scenario_id, url, page_title)
SELECT m.generated_id, 'https://www.northernfoodbank.example/donate', 'Donate to the Northern Food Bank'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'websites' AND m.source_id = 14;

INSERT INTO website_blocks (scenario_id, block_order, block_type, content)
SELECT m.generated_id, v.block_order, v.block_type, v.content
FROM seed_scenario_id_map AS m
JOIN (VALUES
        (0, 'heading', '{"level": 2, "text": "Help Your Neighbours This Winter"}'::jsonb),
        (1, 'text', '{"sentences": ["Every $25 donation provides groceries for a family for one week.", "Our winter campaign runs until December 31."]}'::jsonb),
        (2, 'image', '{"src": "", "alt": "Volunteers sorting donated food", "caption": "Volunteers sorting donations at our Main Street warehouse"}'::jsonb),
        (3, 'form', '{"title": "Donation details", "fields": [{"label": "Name", "placeholder": "Your name", "inputType": "text"}, {"label": "Email for receipt", "placeholder": "you@example.com", "inputType": "email"}, {"label": "Donation amount ($)", "placeholder": "25", "inputType": "number"}], "submitLabel": "Continue to Payment"}'::jsonb),
        (4, 'text', '{"sentences": ["Tax receipts are issued for donations of $20 or more.", "Registered charity number 12345 6789 RR0001. You will enter card details on our payment processor''s secure page."]}'::jsonb)
    ) AS v(block_order, block_type, content) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 14;

-- websites scenario source id 15
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Free Token Airdrop', 'A cryptocurrency page offers free tokens and asks you to prove ownership by entering your wallet recovery phrase.', 'Websites', 'Hard', false, true, 'This is a crypto wallet drainer. The page offers free tokens and uses a fake verification step to collect your recovery phrase, which gives whoever has it full control over your funds, with no way to reverse transfers. Never enter a recovery phrase on a website, and treat any unrequested airdrop with suspicion.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'websites', 15, id FROM inserted;

INSERT INTO website_scenarios (scenario_id, url, page_title)
SELECT m.generated_id, 'https://mapleswap-airdrop.example/claim', 'Claim Your Token Airdrop'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'websites' AND m.source_id = 15;

INSERT INTO website_blocks (scenario_id, block_order, block_type, content)
SELECT m.generated_id, v.block_order, v.block_type, v.content
FROM seed_scenario_id_map AS m
JOIN (VALUES
        (0, 'text', '{"sentences": ["Connect your wallet to claim 250 free tokens.", "Over 12,000 users have already claimed their airdrop."]}'::jsonb),
        (1, 'text', '{"sentences": ["To verify wallet ownership, enter your 12-word recovery phrase below.", "The airdrop closes tonight at midnight."]}'::jsonb),
        (2, 'form', '{"title": "Wallet verification", "fields": [{"label": "Recovery phrase", "placeholder": "Enter your 12 words", "inputType": "password"}], "submitLabel": "Verify Wallet"}'::jsonb)
    ) AS v(block_order, block_type, content) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 15;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('url', 'The ''airdrop'' site is a standalone domain that imitates an exchange name and has no verifiable connection to a real project.'),
        ('block-1-s1', 'Unrequested free tokens are bait. Real airdrops do not require trusting a random site.'),
        ('block-1-s2', 'The user count is unverifiable social proof meant to make you feel safe following the crowd.'),
        ('block-2-s1', 'A recovery phrase gives full control of a wallet. No legitimate service will ever ask for it.'),
        ('block-2-s2', 'The midnight deadline pushes you to act before you can research the site.'),
        ('block-3', 'Submitting the recovery phrase lets the site''s owners empty your wallet immediately.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 15;

-- websites scenario source id 16
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('New Device Sign-In Alert', 'A streaming service''s own security page warns about a sign-in from a new device and explains how to respond.', 'Websites', 'Hard', false, false, 'This is a legitimate security page. The red warning banner can feel alarming, but the page is on the service''s own domain, it does not demand payment or credentials, it clearly says no action is needed if the sign-in was yours, and it directs you to your own account settings. Urgent-looking design is not a scam signal on its own. What matters is whether the page pressures you to give up information.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'websites', 16, id FROM inserted;

INSERT INTO website_scenarios (scenario_id, url, page_title)
SELECT m.generated_id, 'https://www.streamflix.example/account/security', 'Security Check'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'websites' AND m.source_id = 16;

INSERT INTO website_blocks (scenario_id, block_order, block_type, content)
SELECT m.generated_id, v.block_order, v.block_type, v.content
FROM seed_scenario_id_map AS m
JOIN (VALUES
        (0, 'alert', '{"sentences": ["We detected a sign-in from a new device in Toronto, Ontario."]}'::jsonb),
        (1, 'text', '{"sentences": ["If this was you, no action is needed.", "If it was not you, go to Account Settings and change your password."]}'::jsonb),
        (2, 'button', '{"label": "Review Recent Activity", "tone": "primary", "url": "https://www.streamflix.example/account/activity"}'::jsonb),
        (3, 'text', '{"sentences": ["We will never ask for your card number or password by email, text, or phone."]}'::jsonb)
    ) AS v(block_order, block_type, content) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 16;

-- websites scenario source id 17
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('The Buyer Protection Checkout', 'A seller on an online marketplace sends a link to a ''secure checkout'' page with a confusing address.', 'Websites', 'Hard', false, true, 'This is a marketplace buyer-protection scam. A fake seller sends a link to a copycat checkout page that looks professional, uses the language of safety, and collects card details. The tiny domain mistake is the main clue, and the instruction to stay quiet is another. Always keep payments inside the marketplace''s own app or site, and check the address character by character before entering payment information.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'websites', 17, id FROM inserted;

INSERT INTO website_scenarios (scenario_id, url, page_title)
SELECT m.generated_id, 'https://www.marketp1ace-checkout.example/order/88213', 'Secure Checkout'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'websites' AND m.source_id = 17;

INSERT INTO website_blocks (scenario_id, block_order, block_type, content)
SELECT m.generated_id, v.block_order, v.block_type, v.content
FROM seed_scenario_id_map AS m
JOIN (VALUES
        (0, 'heading', '{"level": 2, "text": "Order Summary"}'::jsonb),
        (1, 'text', '{"sentences": ["Your seller has requested payment through our Buyer Protection service.", "Funds are held safely until you confirm delivery."]}'::jsonb),
        (2, 'form', '{"title": "Payment details", "fields": [{"label": "Name on card", "placeholder": "Full name", "inputType": "text"}, {"label": "Card number", "placeholder": "0000 0000 0000 0000", "inputType": "text"}, {"label": "Expiry date", "placeholder": "MM/YY", "inputType": "text"}, {"label": "Security code (CVV)", "placeholder": "123", "inputType": "text"}], "submitLabel": "Pay $450.00"}'::jsonb),
        (3, 'text', '{"sentences": ["For your protection, do not discuss payment with the seller outside this page."]}'::jsonb)
    ) AS v(block_order, block_type, content) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 17;

INSERT INTO scenario_red_flags (scenario_id, field, reason)
SELECT m.generated_id, v.field, v.reason
FROM seed_scenario_id_map AS m
JOIN (VALUES
        ('url', 'The domain swaps the letter ''l'' for the digit ''1'' in ''marketplace'', a classic look-alike trick.'),
        ('block-2-s1', 'A seller sending you to an outside payment page is a known scam pattern. Real marketplaces handle payments within their own platform.'),
        ('block-3', 'The form captures your full card details for a payment the real marketplace would never route through this page.'),
        ('block-4-s1', 'Telling you not to discuss payment with the seller prevents you from noticing anything is wrong.')
    ) AS v(field, reason) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 17;

-- websites scenario source id 18
WITH inserted AS (
    INSERT INTO scenarios (title, description, category, difficulty, completed, is_scam, explanation)
    VALUES ('Pay Your Hydro Bill', 'A utility company''s bill payment page asks for an account number and card details on its official domain.', 'Websites', 'Hard', false, false, 'This is a legitimate payment page. It does ask for card details, which makes it easy to over-flag, but that is expected on a bill payment page. The address is the utility''s own domain, the page is something you would reach by going to the company yourself, there is no threat or countdown, and it directs you to the number on your own statement if you have a question. Asking for payment information is only suspicious when the site, the sender, or the pressure around it does not add up.')
    RETURNING id
)
INSERT INTO seed_scenario_id_map (source_category, source_id, generated_id)
SELECT 'websites', 18, id FROM inserted;

INSERT INTO website_scenarios (scenario_id, url, page_title)
SELECT m.generated_id, 'https://www.northernhydro.example/pay-bill', 'Pay Your Bill'
FROM seed_scenario_id_map AS m WHERE m.source_category = 'websites' AND m.source_id = 18;

INSERT INTO website_blocks (scenario_id, block_order, block_type, content)
SELECT m.generated_id, v.block_order, v.block_type, v.content
FROM seed_scenario_id_map AS m
JOIN (VALUES
        (0, 'text', '{"sentences": ["Enter your account number and the amount shown on your most recent bill.", "Payments made after 8 PM will be posted the next business day."]}'::jsonb),
        (1, 'form', '{"title": "Bill payment", "fields": [{"label": "Account number", "placeholder": "Found on your bill", "inputType": "text"}, {"label": "Amount ($)", "placeholder": "0.00", "inputType": "number"}, {"label": "Card number", "placeholder": "0000 0000 0000 0000", "inputType": "text"}, {"label": "Expiry date", "placeholder": "MM/YY", "inputType": "text"}], "submitLabel": "Submit Payment"}'::jsonb),
        (2, 'text', '{"sentences": ["Not sure about a balance? Call the number printed on your last statement."]}'::jsonb)
    ) AS v(block_order, block_type, content) ON TRUE
WHERE m.source_category = 'websites' AND m.source_id = 18;

COMMIT;

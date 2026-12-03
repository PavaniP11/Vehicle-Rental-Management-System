# Rove Vehicle Rental Management System

A full-stack vehicle rental starter built with React + Vite, Flask REST APIs, JWT authentication, and MySQL. The repo is split by application layer so a five-person team can work in parallel.

## Features

- Customer registration and login with Werkzeug password hashing and JWT sessions.
- Public searchable/filterable vehicle inventory for cars, bikes, and scooters.
- Vehicle detail pages and booking requests with server-side date/price calculation and overlapping reservation checks.
- Customer booking history and cancellation of eligible future bookings.
- Admin-only dashboard, customer and booking views, and reservation status updates.
- Parameterized MySQL statements, foreign keys, uniqueness constraints, role checks, and simulated payments API (no card data).
- Responsive React interface with loading and error states.

## Requirements

- Python 3.10+
- Node.js 20
- MySQL 8.0

## Local setup

1. Create the schema and sample fleet:

   ```bash
   mysql -u root -p < database/schema.sql
   ```

2. Configure and start the backend:

   ```bash
   cd backend
   python -m venv .venv
   # Windows PowerShell: .venv\Scripts\Activate.ps1
   # macOS/Linux: source .venv/bin/activate
   pip install -r requirements.txt
   copy .env.example .env   # PowerShell; on macOS/Linux use cp
   # Edit .env with local DB credentials and long random secrets.
   python app.py
   ```

   API runs at `http://localhost:5000`; check `GET /api/health`.

3. Start the frontend in another terminal:

   ```bash
   cd frontend
   npm install
   npm run dev
   ```

   Vite serves `http://localhost:5173`. To point it elsewhere, set `VITE_API_URL` (the default is `http://localhost:5000/api`).

4. Register a user through the UI. To grant the first administrator, connect to MySQL and run:

   ```sql
   UPDATE users SET role='admin' WHERE email='your-admin-email@example.com';
   ```

   Sign out and back in so the browser receives a token with the admin role.

## API overview

All routes use the `/api` prefix. Protected routes expect `Authorization: Bearer <token>`.

| Area | Routes |
| --- | --- |
| Auth | `POST /auth/register`, `POST /auth/login`, `GET /auth/me` |
| Vehicles | `GET /vehicles`, `GET /vehicles/:id`, admin `POST/PUT/DELETE /vehicles/:id` (POST collection) |
| Bookings | `POST /bookings`, `GET /bookings/my`, `GET /bookings/:id`, `PUT /bookings/:id/cancel` |
| Admin | `GET /admin/dashboard`, `GET /admin/users`, `GET /admin/bookings`, `PUT /admin/bookings/:id/status` |
| Payments | `POST /payments`, `GET /payments/booking/:booking_id` |

Vehicle listing query parameters: `search`, `type` (`car`, `bike`, `scooter`), `available=true`, `max_price`, and `sort=price_asc|price_desc`.

The payment endpoint records a simulated/cash/UPI payment only after a booking is confirmed or completed. It never collects card numbers. Configure a payment provider separately before using real payments.

## Team workflow (five contributors)

Suggested ownership:

1. Customer React pages: home, navigation, authentication, fleet listing.
2. Customer journey: vehicle details, date selection, booking history.
3. Flask APIs: authentication, vehicle and booking endpoints.
4. MySQL: schema, sample records, and query/index review.
5. Admin experience, API integration, workflow review, GitHub coordination.

Use small feature branches and pull requests. Avoid committing `.env`, generated dependencies, or another teammate's unfinished work.

```bash
git switch main
git pull origin main
git switch -c feature/booking-history
# make and review changes
git add frontend/src
git commit -m "Add customer booking history"
git push -u origin feature/booking-history
# Open a pull request on GitHub; request review before merging.
```

To refresh an existing feature branch after main advances:

```bash
git fetch origin
git switch feature/booking-history
git merge origin/main
# resolve conflicts, run the workflow checks, then push
git push
```

## Workflow verification checklist

- Register twice with the same email; confirm the second request is rejected.
- Log in as a customer and confirm `/api/auth/me` returns the account.
- Load the fleet, search by make/name, filter by category, and sort by price.
- Open a vehicle, submit a valid booking, and confirm the server-calculated days and amount.
- Try a return date before pickup and an overlapping booking; both should be rejected.
- Review booking history and cancel a future pending/confirmed booking.
- Promote an account to admin and sign in; review dashboard, customer list, and booking status actions.
- Attempt admin routes as a customer; expect HTTP 403.
- Confirm only a confirmed/completed booking can create a simulated payment record.

## Notes for production hardening

Use strong distinct secrets, HTTPS, managed database credentials, production CORS origins, rate limiting, structured migrations, and an application server (for example Gunicorn) behind a reverse proxy. The local Flask debug server is for development only. Vehicle images currently use external URLs; production deployments should use controlled object storage and validate uploaded files.

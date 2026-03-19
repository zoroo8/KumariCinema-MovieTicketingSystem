# KumariCinemas – Web-Based Movie Ticketing System

A web-based movie ticket booking and cinema management system developed using **ASP.NET WebForms with C#** and **Oracle Database**.  
The project was built focused on **database design, normalization, ER modeling, and web-based database application development**.

The system allows users to browse movies, view showtimes, and book tickets, while administrators can manage movies, theaters, halls, pricing, and bookings through a centralized dashboard.

---

## 📂 Project Structure

The repository contains the following directories and files:

### `Admin/`
- Admin panel used to manage the cinema system through CRUD operations and analytics.
- Files include:
  - `Dashboard.aspx` – Admin dashboard displaying statistics, recent bookings, and upcoming shows.
  - `Movies.aspx` – Manage movie records (add, update, delete movies).
  - `Theater.aspx` – Manage theater locations and details.
  - `Halls.aspx` – Manage cinema halls and seating capacities.
  - `Shows.aspx` – Schedule movie showtimes.
  - `Bookings.aspx` – View and manage booking records.
  - `Tickets.aspx` – Manage issued tickets.
  - `Users.aspx` – Manage registered users.
  - `Pricing.aspx` – Configure ticket pricing tiers.

#### Complex Query Forms
These pages implement advanced SQL queries required for coursework:
  - `ComplexTheaterMovies.aspx` – Displays movies and showtimes available in a selected theater hall.
  - `ComplexUserTicket.aspx` – Displays ticket purchase history for a user over a six-month period.
  - `ComplexOccupancy.aspx` – Displays the top three theater halls with the highest seat occupancy percentage for a selected movie.

---

### `User/`
- Customer-facing pages that allow users to interact with the system.
- Files include:
  - `Userdashboard.aspx` – Homepage displaying available movies.
  - `Moviedetail.aspx` – Movie details including showtimes and theater information.
  - `Seatselection.aspx` – Seat selection and ticket booking process.
  - `MyBookings.aspx` – Displays the user's booking history.
  - `Profile.aspx` – User profile management.

---

### `Image/`
- Contains static assets used in the application such as:
  - Movie posters
  - Cinema logos
  - Interface graphics

---

### Root Pages
- `Login.aspx` – User authentication page.
- `Register.aspx` – New user registration page.
- `Web.config` – Application configuration and database connection settings.

---

## ✨ Features

### User Features
- User registration and login
- Browse available movies
- View movie details and showtimes
- Select seats and book tickets
- View booking history
- Manage user profile

### Admin Features
- Admin dashboard with system analytics
- Manage movies, theaters, halls, and show schedules
- Manage ticket pricing tiers
- Manage user accounts
- View and manage bookings
- Execute complex analytical queries

### Business Rules
- Users can book multiple tickets for a show.
- Tickets must be purchased at least **1 hour before showtime**, otherwise the booking is automatically cancelled.
- Some theaters may apply **special pricing during holidays or new movie release weeks**.

---

## 🛠 Tech Stack

- **Language:** C#
- **Framework:** ASP.NET WebForms
- **Database:** Oracle Database
- **Database Design Tool:** Oracle SQL Developer Data Modeler
- **Frontend:** HTML, CSS, JavaScript
- **Charts / Analytics:** Chart.js
- **IDE:** Visual Studio

---

## 🗄 Database Design

The database schema was designed using **normalization techniques up to Third Normal Form (3NF)**.

Key steps included:

- Identifying attributes and relationships from the case study.
- Performing normalization:
  - UNF → 1NF → 2NF → 3NF
- Identifying:
  - Primary Keys
  - Foreign Keys
  - Functional Dependencies
  - Partial Dependencies
  - Transitive Dependencies

The final ER model was created using **Oracle SQL Developer Data Modeler** and used to generate the database tables.

---

## 🧩 Core Database Entities

The system database consists of several core entities that manage users, movies, theaters, shows, and ticket bookings. These tables are designed using normalization principles and connected using primary and foreign key relationships.

### USERS
Stores information about registered users of the system.

Attributes include:
- UserID (Primary Key)
- UserName
- UserFirstName
- UserLastName
- UserEmail
- UserPassword
- UserPhoneNo
- Address
- IsAdmin (indicates whether the user is an administrator)

---

### MOVIE
Stores information about movies available in the cinema system.

Attributes include:
- MovieID (Primary Key)
- Title
- Duration
- Language
- Genre
- ReleaseDate
- PosterImage

---

### THEATER
Stores details about cinema theater locations.

Attributes include:
- TheaterID (Primary Key)
- TheaterName
- TheaterCity

---

### HALL
Represents individual halls within a theater where movies are shown.

Attributes include:
- HallID (Primary Key)
- HallNo
- HallCapacity
- TheaterID (Foreign Key referencing THEATER)

---

### SHOW
Stores scheduled movie showtimes.

Attributes include:
- ShowID (Primary Key)
- ShowDate
- ShowTime
- PricingID (Foreign Key referencing PRICING)

---

### PRICING
Stores ticket pricing categories.

Attributes include:
- PricingID (Primary Key)
- PricingType
- TicketPrice

---

### BOOKING
Represents ticket booking transactions made by users.

Attributes include:
- BookingID (Primary Key)
- BookingDate
- BookingStatusID (Foreign Key referencing BOOKINGSTATUS)

---

### BOOKINGSTATUS
Stores the status of ticket bookings and payment information.

Attributes include:
- BookingStatusID (Primary Key)
- BookingStatus
- PaymentStatus
- CancellationDate

---

### TICKET
Represents individual seats booked for a show.

Attributes include:
- TicketID (Primary Key)
- SeatNo

---

### SHOW_MOVIE_HALL
A bridge table linking shows, movies, and halls.

Attributes include:
- ShowID (Foreign Key referencing SHOW)
- MovieID (Foreign Key referencing MOVIE)
- HallID (Foreign Key referencing HALL)

Primary Key:
- (ShowID, MovieID, HallID)

---

### BOOKING_USER_SHOW
Links users, bookings, and shows together.

Attributes include:
- BookingID (Foreign Key referencing BOOKING)
- UserID (Foreign Key referencing USERS)
- ShowID (Foreign Key referencing SHOW)

Primary Key:
- (BookingID, UserID, ShowID)

---

### TICKET_BOOKING
Links tickets to bookings.

Attributes include:
- TicketID (Foreign Key referencing TICKET)
- BookingID (Foreign Key referencing BOOKING)

Primary Key:
- (TicketID, BookingID)

---

## 📊 Complex Queries Implemented

### User Ticket History
Displays all tickets purchased by a specific user during the **last six months**.

### TheaterCityHall Movie
Displays the list of movies and showtimes available in a selected theater hall.

### MovieTheaterCityHallOccupancyPerformer
Displays the **top three theater halls with the highest seat occupancy percentage** for a given movie.  
Only **paid tickets** are considered when calculating seat occupancy.

---

## ⚙️ Setup and Usage

1. Clone the repository:
```bash
git clone https://github.com/yourusername/KumariCinemas.git
```

2. Open the project in Visual Studio.

3. Configure the Oracle database connection in:
```bash
Web.config
```

4. Import the database schema using the generated DDL scripts from Oracle SQL Data Modeler.

5. Insert sample data using SQL INSERT statements.

6. Run the application using IIS Express or Local IIS from Visual Studio.

```bash
git clone https://github.com/yourusername/KumariCinemas.git

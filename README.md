# ✈ AeroportApp – Sistem Management Curse Aeriene
## Instrucțiuni de Instalare și Rulare

---

### 1. Cerințe sistem
- Windows 10/11
- Visual Studio 2022 (cu .NET Desktop Development)
- .NET 10 SDK (sau .NET 8+ cu ajustare în .csproj)
- SQL Server (Express, Developer sau orice ediție)
- SQL Server Management Studio (SSMS) – recomandat

---

### 2. Crearea bazei de date

1. Deschideți **SSMS** și conectați-vă la serverul SQL
2. Deschideți fișierul `CreateDatabase.sql`
3. Executați scriptul (F5 sau butonul Execute)
4. Verificați că baza de date **AeroportDBa** a fost creată

---

### 3. Deschiderea proiectului

1. Deschideți Visual Studio 2022
2. File → Open → Project/Solution
3. Selectați fișierul `AeroportApp.slnx`
4. Așteptați restaurarea pachetelor NuGet (automat)

---

### 4. Configurarea conexiunii

La login, în câmpul **Server SQL**, introduceți:
- `.\SQLEXPRESS` – pentru SQL Server Express local
- `.\SQLSERVER` – pentru SQL Server Developer  
- `DESKTOP-XXXXX\SQLEXPRESS` – cu numele calculatorului
- `.` – pentru instanța default

Apăsați butonul **Test** pentru a verifica conexiunea.

---

### 5. Autentificare (credentiale demo)

| Utilizator | Parolă    | Rol   | Funcții disponibile          |
|------------|-----------|-------|------------------------------|
| `user`     | `user123` | User  | Vizualizare, interogări      |
| `admin`    | `admin123`| Admin | Tot, inclusiv adăugare/anulare|

---

### 6. Funcționalități implementate

| Nr | Funcție                                          |
|----|--------------------------------------------------|
| 1  | Înregistrare cursă nouă (admin)                  |
| 2  | Anulare cursă + arhivare (admin)                 |
| 3  | Orar spre destinație (ordine crescătoare)        |
| 4  | Locuri libere după cod cursă                     |
| 5  | Orar decolare – destinație + interval orar       |
| 6  | Cursa cu cea mai lungă durată                    |
| 7  | Prețul mediu spre o destinație                   |
| 8  | Export curse Luni → Excel (.xlsx) sau Word (.docx)|
| 9  | Locuri disponibile – toate cursele               |
| 10 | Număr avioane la aeroport                        |
| +  | Arhivă curse anulate                             |
| +  | Lista completă avioane                           |
| +  | Statistici pe destinații                         |

---

### 7. Pachetele NuGet utilizate

- `Microsoft.Data.SqlClient` 5.2.1 – conexiune SQL Server
- `ClosedXML` 0.102.2 – export Excel
- `DocumentFormat.OpenXml` 3.1.0 – export Word

---

*Proiect elaborat pentru Colegiu IT, Anul III – Baze de Date*

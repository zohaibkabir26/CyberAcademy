# Application setup

1. Install Visual Studio workload **.NET desktop development**.
2. Open `CyberAcademy.sln`.
3. Allow NuGet restore (the project uses Microsoft.Data.SqlClient 5.2.2).
4. Edit `App.config` connection string:
   - SQL Express: `Server=.\SQLEXPRESS`
   - Default instance: `Server=localhost`
   - LocalDB (if installed): `Server=(localdb)\MSSQLLocalDB`
5. Build > Build Solution.
6. Start the application.

If `ConfigurationManager` is not recognized, add NuGet package `System.Configuration.ConfigurationManager` to the project.
The current project references Microsoft.Data.SqlClient and may need internet once to restore NuGet packages.

# .NET CLI completions

Completions for the .NET CLI (`dotnet`), which comes with .NET SDK.
.NET is, to quote the official documentation, an "open-source developer platform for building many different types of applications".

For more information, see

- [Installation instructions](https://learn.microsoft.com/en-us/dotnet/core/install/),
- [CLI documentation](https://learn.microsoft.com/en-us/dotnet/core/tools/),
- [General dotnet documentation](https://learn.microsoft.com/en-us/dotnet/fundamentals/).

Load them with `use dotnet-completions.nu *`. They are written in Nushell's completion language,
so options and values come with descriptions, and the values come from your workspace:

- projects and solutions below the working directory, and the projects a solution lists;
- the target frameworks, package references, project references and launch profiles of the
  project on the line (read from the project file, so they follow your edits);
- the installed templates (`dotnet new list`), SDKs and runtimes, global and local tools,
  installed workloads, and the sources of your NuGet.Config;
- configurations, runtime identifiers and common MSBuild properties (`-p:Configuration=Release`).

None of them needs the network, and nothing is printed when `dotnet` is missing.

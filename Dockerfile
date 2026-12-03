FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY Asistencia.sln ./
COPY src/Asistencia.Api/Asistencia.Api.csproj src/Asistencia.Api/
RUN dotnet restore src/Asistencia.Api/Asistencia.Api.csproj
COPY src/Asistencia.Api/ src/Asistencia.Api/
RUN dotnet publish src/Asistencia.Api/Asistencia.Api.csproj -c Release -o /app/publish /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
WORKDIR /app
RUN adduser --disabled-password --gecos "" appuser && chown -R appuser /app
USER appuser
EXPOSE 8080
ENV ASPNETCORE_URLS=http://+:8080
COPY --from=build /app/publish .
ENTRYPOINT ["dotnet", "Asistencia.Api.dll"]

### sqlc

Tool that creates the classes to interact with our databases.
- You write the code you want for the database (entities, transactions, how you want function X to impact resource Y, etc) in SQL
- translates that in classes that can be called by the code directly
- **Pros**: absolute control on your database transactions
- **Cons**: you have to write SQL, another skill than OOP
- **Why we chose it**: Some features involving concurrency problems required us to have exact control on SQL transactions, which disqualified ORMs.

### goose

Tool to make Postgres migrations by SQL changes or using Go functions
- wrapper around SQL transactions that use SQL files as base
- Goose can apply existing migrations at Go compile time

### Protobuf

Define serialized objects (messages, services, etc) in a language neutral way, then it generates the code in your chosen language. You just define the data and the methods.
- **Pros**: type safe interfaces, extendable without invalidating existing data. Platform and language neutral
- **Cons**: declarative-like mechanism where code is generated at compile time. Only good for small messages. Messages must be fully parsed each time unlike JSON
- **Why we chose it**: Natural fit with gRPC, saved a lot of code writing.

### gRPC

RPC = Remote Procedure Call, converts payloads to binary format for efficient transfer
- **Pros**: efficient, fast, cross platform, great for microservices
- **Cons**: tighter integration ? not web native ? complex ?
- **Why we chose it**: faster communication with permissions service ?

### OpenFGA

ReBAC (resrource based access control) permissions implementation. Every application primitive is defined (users, groups, events, playlists, songs, etc) with relationships between them (owns song, can edit songs, can participate, can create, etc). OpenFGA generates a graph based on the created resources of the application. When the permission service is queried with a user wanting to do an action, OpenFGA walks the graph to validate the user's request based on it's relationship with the resource.
- **Pros**: Data model translated once into permission graph and subsequent checks are trivial to make. Cascading permission changes when one resource evolves
- **Cons**: Performance cost, tedious to set up initally (permission model, update outbox), heavy work required
- **Why we chose it**: perfect for collaborative apps, easy to work with for developpers

### Flutter

Mobile app framework that uses Dart to compile apps to both iOS and Android


### K6 (load testing infra)



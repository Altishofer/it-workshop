# Architecture styles

**Architecture** is how the parts of a system are cut and connected.

- **Monolith:** one application does everything, like our todo API. Simple to build and run. Gets hard to change when many teams work in it.
- **Microservices:** many small services, each with one job and often its own team and database. Teams can ship independently, but the system becomes harder to run and to debug.
- **Message queue:** a mailbox between services. One service drops a message (*a CV was uploaded*), another picks it up when it is ready (*scan for viruses*). Kafka, RabbitMQ and Amazon SQS are common.
- **CDN** (content delivery network): copies of the web pages on servers around the world, close to the user. We use CloudFront.
- **Scaling:** handling more users. **Vertical:** a bigger machine. **Horizontal:** more copies behind a load balancer, like our `app_copies` in session 8.

```mermaid
flowchart LR
  subgraph Monolith
    A[One app: CVs, interviews, offers] --> DB[(One database)]
  end
  subgraph Microservices
    C[CV service] --> Q{{Queue}} --> S[Scan service]
    I[Interview service]
    O[Offer service]
  end
```

**In a CV:** "migrated a monolith to microservices" is a large, team-wide project; ask about the person's own part.

# Infrastructure Setup Guide

This folder contains the Docker Compose configuration for the EduNex platform's backend services.

## Overview

The infrastructure includes:
- **PostgreSQL Database** - For subscription service data
- **Subscription Service** - Handles billing and subscription management
- **API Gateway** - Routes requests and handles authentication

## Prerequisites

- Docker and Docker Compose installed
- Stripe API keys (for payment processing)
- Access to deployed Auth Service and Keycloak IAM

## External Dependencies

The services connect to already deployed external services:
- **Auth Service**: `https://auth-api.edunex.app`
- **Keycloak IAM**: `https://keycloak-auth.edunex.app`

## Environment Configuration

### Required Stripe Configuration

Before running the services, you need to configure your Stripe API credentials. Update the following environment variables in the `docker-compose.yml` file:

```yaml
STRIPE_API_KEY: your_stripe_secret_key_here
STRIPE_WEBHOOK_SECRET: your_stripe_webhook_secret_here
```

### How to get Stripe credentials:

1. **Stripe API Key**:
   - Go to [Stripe Dashboard](https://dashboard.stripe.com/)
   - Navigate to Developers → API keys
   - Copy your "Secret key" (starts with `sk_test_` for test mode or `sk_live_` for live mode)

2. **Stripe Webhook Secret**:
   - Go to Stripe Dashboard → Developers → Webhooks
   - Create a new webhook endpoint or select an existing one
   - Copy the "Signing secret" (starts with `whsec_`)

## Setup Instructions

### 1. Configure Stripe Keys

Edit the `docker-compose.yml` file and replace the placeholder values:

```yaml
# Replace these placeholders with your actual Stripe credentials
STRIPE_API_KEY: your_stripe_secret_key_here
STRIPE_WEBHOOK_SECRET: your_stripe_webhook_secret_here
```

### 2. Start the Services

Run the following command from the infrastructure directory:

```bash
docker-compose up -d
```

This will:
- Start PostgreSQL database with initialization scripts
- Build and start the subscription service
- Build and start the API gateway

### 3. Verify Services

Check if all services are running:

```bash
docker-compose ps
```

Check service health:

```bash
# Subscription Service
curl http://localhost:8083/actuator/health

# API Gateway
curl http://localhost:8090/actuator/health
```

## Service Endpoints

- **API Gateway**: `http://localhost:8090`
- **Subscription Service**: `http://localhost:8083`
- **PostgreSQL Database**: `localhost:5435`

## Database Access

- **Host**: localhost
- **Port**: 5435
- **Database**: subscription_db
- **Username**: subscription_user
- **Password**: subscription_pass

## Troubleshooting

### Common Issues

1. **Service fails to start**: Check Docker logs
   ```bash
   docker-compose logs [service-name]
   ```

2. **Database connection issues**: Ensure PostgreSQL is healthy
   ```bash
   docker-compose logs subscription-db
   ```

3. **Stripe configuration errors**: Verify your API keys are correct and have proper permissions

### Useful Commands

```bash
# View logs for all services
docker-compose logs -f

# View logs for specific service
docker-compose logs -f subscription-service

# Restart a specific service
docker-compose restart subscription-service

# Stop all services
docker-compose down

# Stop and remove volumes (caution: this will delete database data)
docker-compose down -v
```

## Network Configuration

All services run on the `edunex-platform-network` bridge network, allowing internal communication between containers.

## Volume Management

- **subscription_db_data**: Persists PostgreSQL data
- **Database initialization**: Uses `./db/subscriptions_init.sql` for initial schema setup

## Security Notes

- Never commit actual Stripe API keys to version control
- Use environment variables or secure secrets management in production
- The current configuration is suitable for development/testing environments

## Production Considerations

For production deployment:
1. Use production Stripe keys instead of test keys
2. Configure proper SSL/TLS certificates
3. Set up proper logging and monitoring
4. Use secrets management for sensitive credentials
5. Configure proper backup strategies for the database

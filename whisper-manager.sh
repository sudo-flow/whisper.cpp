#!/bin/bash

# Whisper.cpp Service Management Script
# =====================================

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to show help
show_help() {
    echo "Whisper.cpp Service Management Script"
    echo "===================================="
    echo ""
    echo "Usage: $0 [command] [options]"
    echo ""
    echo "Commands:"
    echo "  api [start|stop|restart|logs|status]  - Manage API service"
    echo "  stream [start|stop|restart|logs|status] - Manage streaming service"
    echo "  both [start|stop|restart]             - Manage both services"
    echo "  status                               - Show status of all services"
    echo "  logs [api|stream|both]               - Show logs for services"
    echo "  clean                                - Clean up containers and volumes"
    echo "  help                                 - Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 api start                         # Start API service"
    echo "  $0 stream logs                       # Show streaming service logs"
    echo "  $0 both stop                         # Stop both services"
    echo "  $0 status                            # Show all service statuses"
}

# Function to manage API service
manage_api() {
    local action=$1
    case $action in
        start)
            print_status "Starting API service..."
            docker compose up -d
            if [ $? -eq 0 ]; then
                print_success "API service started successfully"
                print_status "API available at: http://localhost:8080"
            else
                print_error "Failed to start API service"
            fi
            ;;
        stop)
            print_status "Stopping API service..."
            docker compose down
            print_success "API service stopped"
            ;;
        restart)
            print_status "Restarting API service..."
            docker compose restart
            print_success "API service restarted"
            ;;
        logs)
            print_status "Showing API service logs..."
            docker compose logs -f
            ;;
        status)
            print_status "API service status:"
            docker compose ps
            ;;
        *)
            print_error "Unknown action: $action"
            echo "Valid actions: start, stop, restart, logs, status"
            exit 1
            ;;
    esac
}

# Function to manage streaming service
manage_stream() {
    local action=$1
    case $action in
        start)
            print_status "Starting streaming service..."
            docker compose -f docker-compose.stream.yml up -d
            if [ $? -eq 0 ]; then
                print_success "Streaming service started successfully"
                print_status "Streaming service is now listening for audio input"
            else
                print_error "Failed to start streaming service"
            fi
            ;;
        stop)
            print_status "Stopping streaming service..."
            docker compose -f docker-compose.stream.yml down
            print_success "Streaming service stopped"
            ;;
        restart)
            print_status "Restarting streaming service..."
            docker compose -f docker-compose.stream.yml restart
            print_success "Streaming service restarted"
            ;;
        logs)
            print_status "Showing streaming service logs..."
            docker compose -f docker-compose.stream.yml logs -f
            ;;
        status)
            print_status "Streaming service status:"
            docker compose -f docker-compose.stream.yml ps
            ;;
        *)
            print_error "Unknown action: $action"
            echo "Valid actions: start, stop, restart, logs, status"
            exit 1
            ;;
    esac
}

# Function to manage both services
manage_both() {
    local action=$1
    case $action in
        start)
            print_status "Starting both services..."
            manage_api start
            manage_stream start
            print_success "Both services started successfully"
            ;;
        stop)
            print_status "Stopping both services..."
            manage_api stop
            manage_stream stop
            print_success "Both services stopped"
            ;;
        restart)
            print_status "Restarting both services..."
            manage_both stop
            manage_both start
            ;;
        *)
            print_error "Unknown action: $action"
            echo "Valid actions: start, stop, restart"
            exit 1
            ;;
    esac
}

# Function to show status of all services
show_status() {
    print_status "Status of all Whisper services:"
    echo ""
    echo "API Service:"
    docker compose ps
    echo ""
    echo "Streaming Service:"
    docker compose -f docker-compose.stream.yml ps
    echo ""
    print_status "Resource Usage:"
    docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}"
}

# Function to show logs
show_logs() {
    local service=$1
    case $service in
        api)
            manage_api logs
            ;;
        stream)
            manage_stream logs
            ;;
        both)
            print_status "Showing logs for both services (API first, then Stream):"
            echo "=== API Service Logs ==="
            docker compose logs --tail=50
            echo ""
            echo "=== Streaming Service Logs ==="
            docker compose -f docker-compose.stream.yml logs --tail=50
            ;;
        *)
            print_error "Unknown service: $service"
            echo "Valid services: api, stream, both"
            exit 1
            ;;
    esac
}

# Function to clean up
clean_up() {
    print_warning "This will stop all services and remove containers and volumes"
    read -p "Are you sure? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_status "Stopping all services..."
        docker compose down -v
        docker compose -f docker-compose.stream.yml down -v
        print_status "Pruning unused Docker objects..."
        docker system prune -f
        print_success "Cleanup completed"
    else
        print_status "Cleanup cancelled"
    fi
}

# Main script logic
main() {
    # Check if Docker is running
    if ! docker info >/dev/null 2>&1; then
        print_error "Docker is not running. Please start Docker and try again."
        exit 1
    fi

    # Check if docker-compose is available
    if ! command -v docker compose >/dev/null 2>&1; then
        print_error "Docker Compose is not available. Please install Docker Compose and try again."
        exit 1
    fi

    case $1 in
        api)
            manage_api $2
            ;;
        stream)
            manage_stream $2
            ;;
        both)
            manage_both $2
            ;;
        status)
            show_status
            ;;
        logs)
            show_logs $2
            ;;
        clean)
            clean_up
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            print_error "Unknown command: $1"
            show_help
            exit 1
            ;;
    esac
}

# Run main function with all arguments
main "$@"
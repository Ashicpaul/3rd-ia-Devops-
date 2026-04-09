import pytest
from app import app


@pytest.fixture
def client():
    """Create a test client for the Flask application."""
    app.config['TESTING'] = True
    with app.test_client() as client:
        yield client


def test_home_page_loads(client):
    """Test that the home page loads successfully."""
    response = client.get('/')
    assert response.status_code == 200


def test_health_endpoint(client):
    """Test that the health endpoint returns ok status."""
    response = client.get('/health')
    assert response.status_code == 200
    assert b'ok' in response.data


def test_add_task(client):
    """Test that adding a task redirects correctly."""
    response = client.post('/add', data={'title': 'Test Task'})
    assert response.status_code == 302  # redirect after add


def test_empty_task_not_added(client):
    """Test that an empty task title doesn't crash the app."""
    response = client.post('/add', data={'title': ''})
    assert response.status_code == 302

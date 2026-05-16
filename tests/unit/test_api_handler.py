import json

from lambdas.api.app import lambda_handler


def test_health_handler() -> None:
    event = {
        "rawPath": "/health",
        "requestContext": {"http": {"method": "GET"}},
    }

    response = lambda_handler(event, None)

    assert response["statusCode"] == 200
    assert json.loads(response["body"]) == {"status": "ok"}


def test_unknown_route() -> None:
    event = {
        "rawPath": "/missing",
        "requestContext": {"http": {"method": "GET"}},
    }

    response = lambda_handler(event, None)

    assert response["statusCode"] == 404

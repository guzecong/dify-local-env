from flask_orjson import OrjsonProvider

from dify_app import DifyApp


def init_app(app: DifyApp):
    """Initialize FlaSK_PLACEHOLDER extension for faster JSON serialization"""
    app.json = OrjsonProvider(app)

def public_config(environment):
    return {"APP_ENV": environment.get("APP_ENV", "local")}

import os
import boto3

rds = boto3.client("rds", region_name=os.environ["AWS_REGION"])
DB_ID = os.environ["DB_INSTANCE_IDENTIFIER"]

def lambda_handler(event, context):
    action = event.get("action", "").lower()
    resp = rds.describe_db_instances(DBInstanceIdentifier=DB_ID)
    status = resp["DBInstances"][0]["DBInstanceStatus"]

    if action == "stop":
        if status == "available":
            rds.stop_db_instance(DBInstanceIdentifier=DB_ID)
            return {"status": "stopping", "db": DB_ID}
        return {"status": f"skipped_stop_in_{status}_state", "db": DB_ID}

    elif action == "start":
        if status == "stopped":
            rds.start_db_instance(DBInstanceIdentifier=DB_ID)
            return {"status": "starting", "db": DB_ID}
        return {"status": f"skipped_start_in_{status}_state", "db": DB_ID}

    raise ValueError(f"Unsupported action: {action}")

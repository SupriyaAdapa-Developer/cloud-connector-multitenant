"""End-to-end demo: connect as Tenant A, list records, insert one, prove
that switching to Tenant B can't see Tenant A's data.

Usage:
    SQL_SERVER=... SQL_DB=... SQL_USER=... SQL_PASSWORD=... python client/demo.py
"""
from __future__ import annotations

import json
import os

from connector import CloudConnector

TENANT_A = "AAAAAAAA-1111-1111-1111-111111111111"
TENANT_B = "BBBBBBBB-2222-2222-2222-222222222222"


def main() -> int:
    conn = CloudConnector(
        server=os.environ["SQL_SERVER"],
        database=os.environ["SQL_DB"],
        user=os.environ["SQL_USER"],
        password=os.environ["SQL_PASSWORD"],
    )

    with conn.session(tenant_id=TENANT_A) as cur:
        before = conn.list_records(cur)
        print(f"Tenant A sees {len(before)} records before insert.")

        new_id = conn.add_record(
            cur, title="demo run", amount=99.99,
            metadata=json.dumps({"source": "client/demo.py"}),
        )
        print(f"Tenant A inserted record #{new_id}.")

        after = conn.list_records(cur)
        print(f"Tenant A sees {len(after)} records after insert.")

    with conn.session(tenant_id=TENANT_B) as cur:
        b_records = conn.list_records(cur)
        for r in b_records:
            assert r.tenant_id == TENANT_B, f"RLS leaked: tenant_b saw {r.tenant_id}"
        print(f"Tenant B sees {len(b_records)} records — none from Tenant A.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

"""Multi-tenant Azure SQL connector.

Wraps pyodbc with a context manager that sets SESSION_CONTEXT('TenantId')
on every connection — RLS policies use this to filter rows.
"""
from __future__ import annotations

import contextlib
import logging
import os
from dataclasses import dataclass
from typing import Iterator, List, Optional

import pyodbc

logger = logging.getLogger(__name__)


@dataclass
class Record:
    record_id: int
    tenant_id: str
    title: str
    status: str
    amount: Optional[float]
    metadata: Optional[str]
    updated_utc: str


class CloudConnector:
    """Minimal client for the multi-tenant DB.

    Example:
        >>> conn = CloudConnector(
        ...     server="myserver.database.windows.net",
        ...     database="multitenant",
        ...     user="svc_app",
        ...     password=os.environ["SQL_PASSWORD"],
        ... )
        >>> with conn.session(tenant_id="AAAAAAAA-1111-1111-1111-111111111111") as cur:
        ...     records = conn.list_records(cur)
    """

    def __init__(self, server: str, database: str, user: str, password: str,
                 driver: str = "{ODBC Driver 18 for SQL Server}", timeout: int = 30) -> None:
        self.conn_str = (
            f"Driver={driver};Server=tcp:{server},1433;Database={database};"
            f"Uid={user};Pwd={password};Encrypt=yes;TrustServerCertificate=no;"
            f"Connection Timeout={timeout};"
        )

    @contextlib.contextmanager
    def session(self, tenant_id: str) -> Iterator[pyodbc.Cursor]:
        cn = pyodbc.connect(self.conn_str, autocommit=False)
        try:
            cur = cn.cursor()
            cur.execute("EXEC sp_set_session_context @key=N'TenantId', @value=?", tenant_id)
            yield cur
            cn.commit()
        except Exception:
            cn.rollback()
            raise
        finally:
            cn.close()

    def list_records(self, cur: pyodbc.Cursor, status: Optional[str] = None,
                     top: int = 100) -> List[Record]:
        cur.execute("EXEC app.sp_GetTenantRecords @Status=?, @Top=?", status, top)
        rows = cur.fetchall()
        return [Record(
            record_id=r.RecordId,
            tenant_id=str(r.TenantId),
            title=r.Title,
            status=r.Status,
            amount=float(r.Amount) if r.Amount is not None else None,
            metadata=r.Metadata,
            updated_utc=r.UpdatedUtc.isoformat(),
        ) for r in rows]

    def add_record(self, cur: pyodbc.Cursor, title: str, status: str = "open",
                   amount: Optional[float] = None, metadata: Optional[str] = None) -> int:
        cur.execute(
            "DECLARE @id BIGINT; "
            "EXEC app.sp_AddRecord @Title=?, @Status=?, @Amount=?, @Metadata=?, @RecordId=@id OUTPUT; "
            "SELECT @id;",
            title, status, amount, metadata,
        )
        new_id = cur.fetchone()[0]
        return int(new_id)

CREATE TABLE [dbo].[ProcedureChangeLog] (
    [EventTime]   DATETIME       NULL,
    [EventType]   NVARCHAR (100) NULL,
    [ObjectName]  NVARCHAR (100) NULL,
    [LoginName]   NVARCHAR (100) NULL,
    [UserName]    NVARCHAR (100) NULL,
    [CommandText] NVARCHAR (MAX) NULL,
    [ObjectType]  NVARCHAR (100) NULL,
    [SchemaName]  NVARCHAR (100) NULL,
    [HostName]    NVARCHAR (100) NULL
);


GO


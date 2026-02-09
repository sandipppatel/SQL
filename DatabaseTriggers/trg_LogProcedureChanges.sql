
CREATE TRIGGER trg_LogProcedureChanges
ON DATABASE
FOR 
    CREATE_PROCEDURE, ALTER_PROCEDURE, DROP_PROCEDURE,
    CREATE_VIEW, ALTER_VIEW, DROP_VIEW,
    CREATE_FUNCTION, ALTER_FUNCTION, DROP_FUNCTION,
    CREATE_TYPE,  DROP_TYPE
AS
BEGIN
    SET NOCOUNT ON;
 
    INSERT INTO dbo.ProcedureChangeLog (
        EventTime,
        EventType,
        ObjectName,
        LoginName,
        UserName,
        CommandText,
        ObjectType,
        SchemaName,
        HostName
    )
    SELECT 
        GETDATE(),
        EVENTDATA().value('(/EVENT_INSTANCE/EventType)[1]', 'NVARCHAR(100)'),
        EVENTDATA().value('(/EVENT_INSTANCE/ObjectName)[1]', 'NVARCHAR(100)'),
        SYSTEM_USER,
        USER,
        EVENTDATA().value('(/EVENT_INSTANCE/TSQLCommand/CommandText)[1]', 'NVARCHAR(MAX)'),
        EVENTDATA().value('(/EVENT_INSTANCE/ObjectType)[1]', 'NVARCHAR(100)'),
        EVENTDATA().value('(/EVENT_INSTANCE/SchemaName)[1]', 'NVARCHAR(100)'),
        HOST_NAME();
END;

GO


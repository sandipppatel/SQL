CREATE TYPE [dbo].[Beta_RequirementChangedLog] AS TABLE (
    [RequirementChangedLogID] INT            NOT NULL,
    [FieldName]               NVARCHAR (255) NULL,
    [OldValue]                NVARCHAR (MAX) NULL,
    [NewValue]                NVARCHAR (MAX) NULL);


GO


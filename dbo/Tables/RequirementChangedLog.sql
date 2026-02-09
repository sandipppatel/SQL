CREATE TABLE [dbo].[RequirementChangedLog] (
    [RequirementChangedLogID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]           INT              NOT NULL,
    [FieldName]               NVARCHAR (255)   NULL,
    [OldValue]                NVARCHAR (MAX)   NULL,
    [NewValue]                NVARCHAR (MAX)   NULL,
    [CreatedBy]               INT              NOT NULL,
    [CreatedDate]             DATETIME         NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementChangedLogID] PRIMARY KEY CLUSTERED ([RequirementChangedLogID] ASC) WITH (FILLFACTOR = 90)
);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementID]
    ON [dbo].[RequirementChangedLog]([RequirementID] ASC) WITH (FILLFACTOR = 85);


GO


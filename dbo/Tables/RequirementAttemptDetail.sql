CREATE TABLE [dbo].[RequirementAttemptDetail] (
    [RequirementAttemptID] INT      IDENTITY (1, 1) NOT NULL,
    [RequirementID]        INT      NOT NULL,
    [AttemptCount]         INT      NULL,
    [CreatedDate]          DATETIME NOT NULL,
    [ModifiedDate]         DATETIME NULL,
    [SourceID]             INT      NULL,
    PRIMARY KEY CLUSTERED ([RequirementAttemptID] ASC) WITH (FILLFACTOR = 85)
);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementID]
    ON [dbo].[RequirementAttemptDetail]([RequirementID] ASC) WITH (FILLFACTOR = 90);


GO


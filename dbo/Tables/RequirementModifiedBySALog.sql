CREATE TABLE [dbo].[RequirementModifiedBySALog] (
    [RequirementID]                INT              NOT NULL,
    [UserID]                       INT              NOT NULL,
    [ModifiedDate]                 DATETIME         NOT NULL,
    [RequirementModifiedBySALogID] INT              IDENTITY (1, 1) NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([RequirementModifiedBySALogID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequirementModifiedBySALog_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_RequirementModifiedBySALog_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementModifiedBySALog_RequirementID_UserID]
    ON [dbo].[RequirementModifiedBySALog]([RequirementID] ASC, [UserID] ASC) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementModifiedBySALog_ModifiedDate]
    ON [dbo].[RequirementModifiedBySALog]([ModifiedDate] ASC)
    INCLUDE([UserID]) WITH (FILLFACTOR = 85);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementModifiedBySALog_UserID_ModifiedDate]
    ON [dbo].[RequirementModifiedBySALog]([UserID] ASC, [ModifiedDate] ASC) WITH (FILLFACTOR = 85);


GO


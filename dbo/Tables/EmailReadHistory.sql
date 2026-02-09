CREATE TABLE [dbo].[EmailReadHistory] (
    [EmailReadHistoryID]    INT              IDENTITY (1, 1) NOT NULL,
    [EmailReceiveFromSvcID] INT              NOT NULL,
    [RequirementID]         INT              NULL,
    [CreatedDate]           DATETIME         NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmailReadHistory] PRIMARY KEY CLUSTERED ([EmailReadHistoryID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmailReadHistory_EmailReceiveFromSvcMaster] FOREIGN KEY ([EmailReceiveFromSvcID]) REFERENCES [dbo].[EmailReceiveFromSvcMaster] ([EmailReceiveFromSvcID]),
    CONSTRAINT [FK_EmailReadHistory_requirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO


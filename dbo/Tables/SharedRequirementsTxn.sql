CREATE TABLE [dbo].[SharedRequirementsTxn] (
    [SharedRequirementsTxnID] INT      IDENTITY (1, 1) NOT NULL,
    [RequirementID]           INT      NOT NULL,
    [PortalNameID]            INT      NOT NULL,
    [CreatedDate]             DATETIME DEFAULT (getdate()) NULL,
    [CreatedBy]               INT      NULL,
    [Status]                  BIT      DEFAULT ((1)) NULL,
    [IsHighlighted]           BIT      DEFAULT ((1)) NULL,
    [CompanyID]               INT      DEFAULT ((1)) NULL,
    PRIMARY KEY CLUSTERED ([SharedRequirementsTxnID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID]),
    FOREIGN KEY ([PortalNameID]) REFERENCES [dbo].[PortalNameMaster] ([PortalNameID]),
    FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO


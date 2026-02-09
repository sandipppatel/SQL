CREATE TABLE [dbo].[RequirementPostedOnPortalTxn] (
    [RequirementCheckListTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]             INT              NULL,
    [RequirementPostedOn]       INT              NULL,
    [RequirementPostedText]     VARCHAR (200)    NULL,
    [CreatedDate]               DATETIME         NULL,
    [CompanyID]                 INT              NULL,
    [ModifiedDate]              DATETIME         NULL,
    [CreatedBy]                 INT              NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementPostedOnPortalTxn] PRIMARY KEY CLUSTERED ([RequirementCheckListTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementID]
    ON [dbo].[RequirementPostedOnPortalTxn]([RequirementID] ASC) WITH (FILLFACTOR = 85);


GO


CREATE TABLE [dbo].[RequirementPayRateTXN] (
    [RequirementPayRateTXNID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [PayRateW2]               NUMERIC (9, 2)   NOT NULL,
    [PayRateC2C]              NUMERIC (9, 2)   NOT NULL,
    [RequirementID]           INT              NOT NULL,
    [CompanyID]               TINYINT          CONSTRAINT [DF_RequirementPayRateTXN_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementPayRateTXN] PRIMARY KEY CLUSTERED ([RequirementPayRateTXNID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementPayRateTXN_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO


CREATE TABLE [dbo].[EmailReceiveFromSvcRequirement] (
    [EmailReceiveFromSvcReqID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailReceiveFromSvcID]    INT              NOT NULL,
    [RequirementID]            INT              NOT NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_EmailReceiveFromSvcRequirement_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailReceiveFromSvcReqID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK__EmailRece__Email__53C2623D] FOREIGN KEY ([EmailReceiveFromSvcID]) REFERENCES [dbo].[EmailReceiveFromSvcMaster] ([EmailReceiveFromSvcID]) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT [FK__EmailRece__Requi__54B68676] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

CREATE NONCLUSTERED INDEX [IX_EmailReceiveFromSvcRequirement_EmailReceiveFromSvcID_RequirementID]
    ON [dbo].[EmailReceiveFromSvcRequirement]([EmailReceiveFromSvcID] DESC, [RequirementID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_EmailReceiveFromSvcRequirement_RequirementID]
    ON [dbo].[EmailReceiveFromSvcRequirement]([RequirementID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO


CREATE TABLE [dbo].[RequirementLocation] (
    [RequirementLocationID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [AddressID]             INT              NOT NULL,
    [RequirementID]         INT              NOT NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_RequirementLocation_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementLocation] PRIMARY KEY CLUSTERED ([RequirementLocationID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementLocation_AddressMaster] FOREIGN KEY ([AddressID]) REFERENCES [dbo].[AddressMaster] ([AddressID]),
    CONSTRAINT [FK_RequirementLocation_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementLocation_AddressID]
    ON [dbo].[RequirementLocation]([AddressID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementLocation_RequirementID]
    ON [dbo].[RequirementLocation]([RequirementID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO


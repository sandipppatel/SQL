CREATE TABLE [dbo].[RequirementOtherLocation] (
    [RequirementOtherLocationID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [AddressID]                  INT              NOT NULL,
    [StatusID]                   INT              NOT NULL,
    [RequirementID]              INT              NOT NULL,
    [ActualWorkOrderCode]        VARCHAR (150)    NULL,
    [OtherLocationComment]       VARCHAR (500)    NULL,
    [CompanyID]                  TINYINT          CONSTRAINT [DF_RequirementOtherLocation_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementOtherLocation] PRIMARY KEY CLUSTERED ([RequirementOtherLocationID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementOtherLocation_AddressMaster] FOREIGN KEY ([AddressID]) REFERENCES [dbo].[AddressMaster] ([AddressID]),
    CONSTRAINT [FK_RequirementOtherLocation_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_RequirementOtherLocation_StatusMaster] FOREIGN KEY ([StatusID]) REFERENCES [dbo].[StatusMaster] ([StatusID])
);


GO


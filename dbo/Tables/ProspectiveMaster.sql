CREATE TABLE [dbo].[ProspectiveMaster] (
    [ProspectiveID]              INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ContractTypeID]             INT              NULL,
    [ProspectiveDistanceInMiles] NUMERIC (9, 2)   NOT NULL,
    [Amount]                     NUMERIC (9, 2)   NOT NULL,
    [PayRateID]                  INT              NOT NULL,
    [Availability]               VARCHAR (100)    NULL,
    [Comments]                   VARCHAR (1000)   NULL,
    [CompanyID]                  TINYINT          CONSTRAINT [DF_ProspectiveMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ProspectiveMaster] PRIMARY KEY CLUSTERED ([ProspectiveID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ProspectiveMaster_ContractTypeMaster] FOREIGN KEY ([ContractTypeID]) REFERENCES [dbo].[ContractTypeMaster] ([ContractTypeID]),
    CONSTRAINT [FK_ProspectiveMaster_PayRateTypeMaster] FOREIGN KEY ([PayRateID]) REFERENCES [dbo].[PayRateTypeMaster] ([PayRateTypeID])
);


GO


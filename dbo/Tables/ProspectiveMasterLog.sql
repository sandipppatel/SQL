CREATE TABLE [dbo].[ProspectiveMasterLog] (
    [ProspectiveMasterLogID]     INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ProspectiveID]              INT              NULL,
    [ContractTypeID]             INT              NULL,
    [ProspectiveDistanceInMiles] NUMERIC (9, 2)   NULL,
    [Amount]                     NUMERIC (9, 2)   NULL,
    [PayRateID]                  INT              NULL,
    [Availability]               VARCHAR (100)    NULL,
    [Comments]                   VARCHAR (1000)   NULL,
    [CompanyID]                  TINYINT          NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ProspectiveMasterLog] PRIMARY KEY CLUSTERED ([ProspectiveMasterLogID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO


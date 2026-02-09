CREATE TABLE [dbo].[GrossProfitMarginHiredIncentiveMaster] (
    [GPMHiredIncentiveID]      INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [GPMIncentiveTypeID]       INT              NOT NULL,
    [MinGPMRate]               INT              NOT NULL,
    [MaxGPMRate]               INT              NOT NULL,
    [QualifiedIncentiveAmount] NUMERIC (10, 2)  NOT NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_GrossProfitMarginHiredIncentiveMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_GrossProfitMarginHiredIncentiveMaster] PRIMARY KEY CLUSTERED ([GPMHiredIncentiveID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_GrossProfitMarginHiredIncentiveMaster_GrossProfitMarginIncentiveTypeMaster] FOREIGN KEY ([GPMIncentiveTypeID]) REFERENCES [dbo].[GrossProfitMarginIncentiveTypeMaster] ([GPMIncentiveTypeID])
);


GO


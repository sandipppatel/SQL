CREATE TABLE [dbo].[HiredIncentiveQualifiedHours] (
    [HiredIncentiveQualifiedHoursID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [GPMIncentiveTypeID]             INT              NOT NULL,
    [HiredIncentiveQualifiedHours]   INT              NOT NULL,
    [CompanyID]                      TINYINT          CONSTRAINT [DF_HiredIncentiveQualifiedHours_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_HiredIncentiveQualifiedHours] PRIMARY KEY CLUSTERED ([HiredIncentiveQualifiedHoursID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_HiredIncentiveQualifiedHours_GrossProfitMarginIncentiveTypeMaster] FOREIGN KEY ([GPMIncentiveTypeID]) REFERENCES [dbo].[GrossProfitMarginIncentiveTypeMaster] ([GPMIncentiveTypeID])
);


GO


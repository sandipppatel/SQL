CREATE TABLE [dbo].[SeverityTypeMaster] (
    [SeverityTypeID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SeverityType]   VARCHAR (50)     NOT NULL,
    [SeverityHours]  INT              NOT NULL,
    [CompanyID]      TINYINT          CONSTRAINT [DF_SeverityTypeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SeverityTypeMaster] PRIMARY KEY CLUSTERED ([SeverityTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO


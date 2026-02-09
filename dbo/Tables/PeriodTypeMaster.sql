CREATE TABLE [dbo].[PeriodTypeMaster] (
    [PeriodTypeID]   TINYINT          IDENTITY (1, 1) NOT NULL,
    [PeriodTypeText] VARCHAR (50)     NULL,
    [CompanyID]      TINYINT          CONSTRAINT [DF_PeriodTypeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_PeriodTypeMaster] PRIMARY KEY CLUSTERED ([PeriodTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO


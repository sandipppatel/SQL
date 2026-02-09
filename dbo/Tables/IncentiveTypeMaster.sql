CREATE TABLE [dbo].[IncentiveTypeMaster] (
    [IncentiveTypeID]   INT              IDENTITY (1, 1) NOT NULL,
    [IncentiveTypeText] VARCHAR (50)     NOT NULL,
    [CompanyID]         TINYINT          NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_IncentiveTypeMaster] PRIMARY KEY CLUSTERED ([IncentiveTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO


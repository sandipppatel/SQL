CREATE TABLE [dbo].[CompanyTypeMaster] (
    [CompanyTypeID]   TINYINT          IDENTITY (1, 1) NOT NULL,
    [CompanyTypeText] VARCHAR (50)     NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CompanyTypeMaster] PRIMARY KEY CLUSTERED ([CompanyTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO


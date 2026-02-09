CREATE TABLE [dbo].[CompanyUserTypeMaster] (
    [CompanyUserTypeID] INT              IDENTITY (1, 1) NOT NULL,
    [CompanyUserType]   VARCHAR (100)    NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CompanyUserTypeMaster] PRIMARY KEY CLUSTERED ([CompanyUserTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO


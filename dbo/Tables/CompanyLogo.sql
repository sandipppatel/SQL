CREATE TABLE [dbo].[CompanyLogo] (
    [CompanyLogoID]    INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CompanyLogoImage] VARBINARY (MAX)  NOT NULL,
    [CompanyLogoName]  VARCHAR (300)    NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_CompanyLogo_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CompanyLogo] PRIMARY KEY CLUSTERED ([CompanyLogoID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO


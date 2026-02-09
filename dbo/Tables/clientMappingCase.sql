CREATE TABLE [dbo].[clientMappingCase] (
    [ID]          INT              IDENTITY (1, 1) NOT NULL,
    [NewClientID] INT              NULL,
    [OldClientID] INT              NULL,
    [CompanyID]   TINYINT          CONSTRAINT [DF_clientMappingCase_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL
);


GO


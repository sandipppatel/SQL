CREATE TABLE [dbo].[M_documentMapping] (
    [ID]        INT              IDENTITY (1, 1) NOT NULL,
    [OldID]     INT              NULL,
    [NewID]     INT              NULL,
    [DocName]   VARCHAR (300)    NULL,
    [CompanyID] TINYINT          CONSTRAINT [DF_M_documentMapping_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]    UNIQUEIDENTIFIER NULL
);


GO


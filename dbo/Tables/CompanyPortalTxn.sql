CREATE TABLE [dbo].[CompanyPortalTxn] (
    [CompanyPortalID] INT              IDENTITY (1, 1) NOT NULL,
    [PortalNameID]    INT              NOT NULL,
    [CompanyID]       INT              NOT NULL,
    [WorkspaceID]     INT              NOT NULL,
    [CreatedBy]       INT              NOT NULL,
    [CreatedDate]     DATETIME         CONSTRAINT [DF_CompanyPortalTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CompanyPortalTxn] PRIMARY KEY CLUSTERED ([CompanyPortalID] ASC) WITH (FILLFACTOR = 90)
);


GO

